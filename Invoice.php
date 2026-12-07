<?php
require_once __DIR__ . '/db.php';

class Invoice
{
    private $invoiceUserTable = 'invoice_user';
    private $invoiceOrderTable = 'invoice_order';
    private $invoiceOrderItemTable = 'invoice_order_item';
    private $invoiceClientTable = 'invoice_client';
    /** @var mysqli */
    private $dbConnect;
    /** @var array<string, array<string, bool>> */
    private $tableColumnCache = [];
    /** @var string */
    private $lastDbError = '';

    public function __construct()
    {
        global $c;
        $this->dbConnect = $c;
    }

    public function getLastDbError()
    {
        return $this->lastDbError;
    }

    private function setLastDbError($message)
    {
        $this->lastDbError = trim((string) $message);
    }

    /** @return array<string, bool> */
    private function getTableColumnMap($tableName)
    {
        if (isset($this->tableColumnCache[$tableName])) {
            return $this->tableColumnCache[$tableName];
        }

        $map = [];
        $tableSafe = mysqli_real_escape_string($this->dbConnect, $tableName);
        try {
            $result = mysqli_query($this->dbConnect, "SHOW COLUMNS FROM `{$tableSafe}`");
        } catch (\mysqli_sql_exception $e) {
            // Missing table (or no privilege): treat as having no columns.
            $result = false;
        }
        if ($result) {
            while ($row = mysqli_fetch_assoc($result)) {
                $field = isset($row['Field']) ? (string) $row['Field'] : '';
                if ($field !== '') {
                    $map[$field] = true;
                }
            }
            mysqli_free_result($result);
        }

        $this->tableColumnCache[$tableName] = $map;
        return $map;
    }

    private function hasTableColumn($tableName, $columnName)
    {
        $columns = $this->getTableColumnMap($tableName);
        return isset($columns[$columnName]);
    }

    private function clearTableColumnCache($tableName)
    {
        unset($this->tableColumnCache[$tableName]);
    }

    private function getInvoiceItemMonthColumnName()
    {
        if ($this->hasTableColumn($this->invoiceOrderItemTable, 'item_month')) {
            return 'item_month';
        }
        if ($this->hasTableColumn($this->invoiceOrderItemTable, 'month')) {
            return 'month';
        }
        return '';
    }

    /** Try to self-heal schema drift on hosting; non-fatal if ALTER is denied. */
    private function ensureInvoiceSchema()
    {
        static $checked = false;
        if ($checked) {
            return;
        }
        $checked = true;

        $tableOrder = $this->invoiceOrderTable;
        $tableItems = $this->invoiceOrderItemTable;
        $clientTableExisted = $this->hasTableColumn($this->invoiceClientTable, 'client_key');
        $queries = [];

        if (!$this->hasTableColumn($tableOrder, 'currency')) {
            $queries[] = "ALTER TABLE `{$tableOrder}` ADD `currency` VARCHAR(10) DEFAULT 'INR' AFTER `supply`";
        }
        if (!$this->hasTableColumn($tableOrder, 'gst_type')) {
            $queries[] = "ALTER TABLE `{$tableOrder}` ADD `gst_type` VARCHAR(20) DEFAULT 'with_gst' AFTER `currency`";
        }
        if (!$this->hasTableColumn($tableOrder, 'invoice_date')) {
            $queries[] = "ALTER TABLE `{$tableOrder}` ADD `invoice_date` DATE NULL AFTER `total`";
        }
        if (!$this->hasTableColumn($tableOrder, 'invoice_no')) {
            $queries[] = "ALTER TABLE `{$tableOrder}` ADD `invoice_no` VARCHAR(20) NULL AFTER `id`";
        }
        if (
            !$this->hasTableColumn($tableItems, 'item_month')
            && !$this->hasTableColumn($tableItems, 'month')
        ) {
            $queries[] = "ALTER TABLE `{$tableItems}` ADD `item_month` VARCHAR(20) NOT NULL DEFAULT '' AFTER `taxable_value`";
        }
        $queries[] = "CREATE TABLE IF NOT EXISTS `invoice_number_reuse` (
            `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            `invoice_no` VARCHAR(20) COLLATE utf8mb4_general_ci NOT NULL,
            `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uq_invoice_number_reuse_no` (`invoice_no`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci";
        $queries[] = "CREATE TABLE IF NOT EXISTS `{$this->invoiceClientTable}` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `user_id` INT NOT NULL,
            `client_key` VARCHAR(191) COLLATE utf8mb4_general_ci NOT NULL,
            `receiver_name` VARCHAR(150) COLLATE utf8mb4_general_ci DEFAULT NULL,
            `receiver_address` TEXT COLLATE utf8mb4_general_ci,
            `gst_no` VARCHAR(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
            `pan_no` VARCHAR(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
            `supply` VARCHAR(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
            `last_invoice_id` INT DEFAULT NULL,
            `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
            `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uq_invoice_client_user_key` (`user_id`, `client_key`),
            KEY `idx_invoice_client_user_name` (`user_id`, `receiver_name`),
            KEY `idx_invoice_client_user_pan` (`user_id`, `pan_no`),
            KEY `idx_invoice_client_user_gst` (`user_id`, `gst_no`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci";

        foreach ($queries as $sql) {
            try {
                if (!mysqli_query($this->dbConnect, $sql)) {
                    error_log('PCS Invoice schema sync warning: ' . mysqli_error($this->dbConnect) . ' SQL=' . $sql);
                }
            } catch (\mysqli_sql_exception $e) {
                // Non-fatal: hosting may deny ALTER/CREATE on this database.
                error_log('PCS Invoice schema sync warning: ' . $e->getMessage() . ' SQL=' . $sql);
            }
        }

        $this->clearTableColumnCache($tableOrder);
        $this->clearTableColumnCache($tableItems);
        $this->clearTableColumnCache($this->invoiceClientTable);

        // First deployment of the client table: import existing invoice
        // customers so View Clients has data immediately.
        if (!$clientTableExisted && $this->hasTableColumn($this->invoiceClientTable, 'client_key')) {
            $this->backfillInvoiceClients();
        }

        if ($this->hasTableColumn($tableOrder, 'invoice_date')) {
            try {
                mysqli_query(
                    $this->dbConnect,
                    "UPDATE `{$tableOrder}` SET `invoice_date` = DATE(`created_at`) WHERE `invoice_date` IS NULL"
                );
            } catch (\mysqli_sql_exception $e) {
                error_log('PCS Invoice invoice_date backfill warning: ' . $e->getMessage());
            }
        }

        if ($this->hasTableColumn($tableOrder, 'invoice_no')) {
            // Never derive invoice numbers from the AUTO_INCREMENT id. On live
            // hosting the id can differ from the real series, which produced
            // numbers such as PCS0078 for INR without-GST invoices.
            $this->backfillMissingInvoiceNumbers();
        }
    }

    /**
     * Remove any legacy database trigger that writes invoice_order.invoice_no.
     * Older deployments used a BEFORE INSERT trigger (and invoice_sequence
     * table) that stamped PCS#### on every invoice, including INR without-GST
     * invoices. That trigger overrides the number generated by PHP, so it must
     * be removed before inserting a new invoice.
     */
    private function removeLegacyInvoiceNumberTrigger()
    {
        $table = $this->invoiceOrderTable;
        $triggerNames = [];

        // SHOW TRIGGERS needs no SELECT privilege on information_schema, which
        // some shared hosts deny (error #1044). It lists the triggers the DB
        // user is allowed to manage on this database.
        try {
            $result = mysqli_query($this->dbConnect, 'SHOW TRIGGERS');
            if ($result) {
                while ($row = mysqli_fetch_assoc($result)) {
                    if ((string) ($row['Table'] ?? '') !== $table) {
                        continue;
                    }
                    $name = trim((string) ($row['Trigger'] ?? ''));
                    $statement = (string) ($row['Statement'] ?? '');
                    if ($name === '') {
                        continue;
                    }
                    if ($name === 'before_invoice_order_insert'
                        || stripos($statement, 'invoice_no') !== false
                        || stripos($statement, 'invoice_sequence') !== false) {
                        $triggerNames[] = $name;
                    }
                }
                mysqli_free_result($result);
            }
        } catch (\mysqli_sql_exception $e) {
            // Even SHOW TRIGGERS can be restricted; fall through to the
            // known legacy trigger name below.
            error_log('PCS Invoice trigger listing warning: ' . $e->getMessage());
        }

        // Always try the known legacy trigger name as well.
        $triggerNames[] = 'before_invoice_order_insert';

        foreach (array_unique($triggerNames) as $name) {
            $escapedName = mysqli_real_escape_string($this->dbConnect, $name);
            try {
                if (!mysqli_query($this->dbConnect, "DROP TRIGGER IF EXISTS `{$escapedName}`")) {
                    // Non-fatal: saveInvoice re-applies the generated number
                    // after INSERT, so a protected trigger cannot change it.
                    error_log('PCS Invoice trigger removal warning: ' . mysqli_error($this->dbConnect));
                }
            } catch (\mysqli_sql_exception $e) {
                error_log('PCS Invoice trigger removal warning: ' . $e->getMessage());
            }
        }

        return true;
    }

    private function getData($sqlQuery)
    {
        $result = mysqli_query($this->dbConnect, $sqlQuery);
        if (!$result) {
            trigger_error('Error in query: ' . mysqli_error($this->dbConnect) . ' SQL: ' . $sqlQuery, E_USER_WARNING);
            return [];
        }
        $data = [];
        while ($row = mysqli_fetch_array($result, MYSQLI_ASSOC)) {
            $data[] = $row;
        }
        return $data;
    }

    private function getNumRows($sqlQuery)
    {
        $result = mysqli_query($this->dbConnect, $sqlQuery);
        if (!$result) {
            trigger_error('Error in query: ' . mysqli_error($this->dbConnect) . ' SQL: ' . $sqlQuery, E_USER_WARNING);
            return 0;
        }
        return mysqli_num_rows($result);
    }

    private function getCurrentUserId()
    {
        return isset($_SESSION['userId']) ? intval($_SESSION['userId']) : 0;
    }

    // User login
    public function loginUsers($email, $password)
    {
        $sqlQuery = "
            SELECT id, email, first_name, last_name, address, mobile 
            FROM " . $this->invoiceUserTable . " 
            WHERE email='" . $email . "' AND password='" . md5($password) . "'";
        return $this->getData($sqlQuery);
    }

    // After Loggedin
    public function checkLoggedIn()
    {
        if (empty($_SESSION['userId'])) {
            header('Location:index.php');
            exit;
        }
    }

    private function normalizeCurrency($currency)
    {
        $currency = strtoupper(trim((string) $currency));
        return $currency === 'USD' ? 'USD' : 'INR';
    }

    private function normalizeGstType($gstType, $currency)
    {
        $gstType = strtolower(trim((string) $gstType));
        if ($currency !== 'INR') {
            return 'without_gst';
        }
        return $gstType === 'without_gst' ? 'without_gst' : 'with_gst';
    }

    private function sanitizeString($value)
    {
        return mysqli_real_escape_string($this->dbConnect, trim((string) $value));
    }

    /** Parse form/DB amount; strips commas so "6,000" and 6000 both work. */
    private function parseAmount($value)
    {
        $cleaned = str_replace([',', ' '], '', trim((string) $value));
        if ($cleaned === '') {
            return 0.0;
        }
        return (float) $cleaned;
    }

    /** @return string[] */
    public function getInvoiceItemMonthChoices()
    {
        return [
            'January', 'February', 'March', 'April', 'May', 'June',
            'July', 'August', 'September', 'October', 'November', 'December',
        ];
    }

    private function normalizeItemMonth($value)
    {
        $value = trim((string) $value);
        if ($value === '') {
            return '';
        }
        $allowed = array_flip($this->getInvoiceItemMonthChoices());
        return isset($allowed[$value]) ? $value : '';
    }

    /** Normalize HTML date input (Y-m-d) for storage; invalid or empty uses today (local PHP date). */
    private function normalizeInvoiceDateForSave($raw)
    {
        $raw = trim((string) $raw);
        if ($raw === '') {
            return date('Y-m-d');
        }
        $dt = DateTime::createFromFormat('Y-m-d', $raw);
        if ($dt instanceof DateTime && $dt->format('Y-m-d') === $raw) {
            return $raw;
        }
        return date('Y-m-d');
    }

    public function formatInvoiceNumber($sequenceNumber)
    {
        $sequenceNumber = max(0, intval($sequenceNumber));
        return 'PCS' . str_pad((string) $sequenceNumber, 4, '0', STR_PAD_LEFT);
    }

    /** INR Without GST invoices use a separate plain 0001, 0002, ... series. */
    public function formatWithoutGstInvoiceNumber($sequenceNumber)
    {
        $sequenceNumber = max(0, intval($sequenceNumber));
        return str_pad((string) $sequenceNumber, 4, '0', STR_PAD_LEFT);
    }

    private function usesWithoutGstNumberSeries($currency, $gstType)
    {
        return strtoupper(trim((string) $currency)) === 'INR'
            && strtolower(trim((string) $gstType)) === 'without_gst';
    }

    /**
     * Highest numeric sequence from invoice_order.invoice_no (not id, not COUNT).
     * Without-GST INR invoices use a separate plain 0001 series.
     */
    private function getMaxInvoiceSequenceNumber($currency = 'INR', $gstType = 'with_gst')
    {
        $table = $this->invoiceOrderTable;
        if (!$this->hasTableColumn($table, 'invoice_no')) {
            return 0;
        }

        if ($this->usesWithoutGstNumberSeries($currency, $gstType)) {
            // Count every plain numeric number, even when that invoice has
            // since been edited to with_gst. Otherwise the same number is
            // handed out twice (live had 0002 stored on a with_gst invoice).
            $sql = "SELECT MAX(CAST(invoice_no AS UNSIGNED)) AS last_invoice
                    FROM `{$table}`
                    WHERE invoice_no REGEXP '^[0-9]+$'";
        } else {
            $sql = "SELECT MAX(CAST(SUBSTRING(invoice_no, 4) AS UNSIGNED)) AS last_invoice
                    FROM `{$table}`
                    WHERE invoice_no REGEXP '^PCS[0-9]+$'";
        }

        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            trigger_error('Error in getMaxInvoiceSequenceNumber: ' . mysqli_error($this->dbConnect), E_USER_WARNING);
            return 0;
        }

        $row = mysqli_fetch_assoc($result);
        mysqli_free_result($result);

        return intval($row['last_invoice'] ?? 0);
    }

    /** True when invoice_order already stores this exact invoice_no. */
    private function invoiceNumberExists($invoiceNo)
    {
        $invoiceNo = trim((string) $invoiceNo);
        if ($invoiceNo === '' || !$this->hasTableColumn($this->invoiceOrderTable, 'invoice_no')) {
            return false;
        }

        $escaped = mysqli_real_escape_string($this->dbConnect, $invoiceNo);
        $sql = "SELECT 1 FROM `{$this->invoiceOrderTable}`
                WHERE invoice_no = '{$escaped}'
                LIMIT 1";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            error_log('PCS Invoice invoiceNumberExists error: ' . mysqli_error($this->dbConnect));
            return false;
        }
        $exists = mysqli_num_rows($result) > 0;
        mysqli_free_result($result);
        return $exists;
    }

    private function getReusableGstInvoiceNumber()
    {
        $sql = "SELECT reuse.invoice_no
                FROM `invoice_number_reuse` AS reuse
                WHERE reuse.invoice_no REGEXP '^PCS[0-9]+$'
                  AND NOT EXISTS (
                      SELECT 1
                      FROM `{$this->invoiceOrderTable}` AS active
                      WHERE active.invoice_no = reuse.invoice_no
                  )
                ORDER BY reuse.id ASC
                LIMIT 1";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            $message = 'Unable to find a deleted GST invoice number: ' . mysqli_error($this->dbConnect);
            $this->setLastDbError($message);
            error_log('PCS Invoice getReusableGstInvoiceNumber error: ' . mysqli_error($this->dbConnect));
            return false;
        }

        $row = mysqli_fetch_assoc($result);
        mysqli_free_result($result);
        return $row ? (string) $row['invoice_no'] : null;
    }

    /**
     * Next invoice number: PCS0049 for GST/USD invoices, plain 0001 for INR
     * Without GST invoices (separate series).
     */
    public function getNextInvoiceNumber($currency = 'INR', $gstType = 'with_gst')
    {
        $usesPlainSeries = $this->usesWithoutGstNumberSeries($currency, $gstType);

        if (!$usesPlainSeries) {
            $reusableNumber = $this->getReusableGstInvoiceNumber();
            if (is_string($reusableNumber)
                && trim($reusableNumber) !== ''
                && !$this->invoiceNumberExists($reusableNumber)
            ) {
                return $reusableNumber;
            }
        }

        $sequence = $this->getMaxInvoiceSequenceNumber($currency, $gstType);
        do {
            $sequence++;
            $candidate = $usesPlainSeries
                ? $this->formatWithoutGstInvoiceNumber($sequence)
                : $this->formatInvoiceNumber($sequence);
        } while ($this->invoiceNumberExists($candidate));

        return $candidate;
    }

    /**
     * Fill invoice_no for legacy/quotation rows that were inserted without a
     * number. Numbers are allocated from the correct series in insert order;
     * they are never derived from the row id.
     */
    private function backfillMissingInvoiceNumbers()
    {
        $table = $this->invoiceOrderTable;
        if (!$this->hasTableColumn($table, 'invoice_no')) {
            return;
        }

        $sql = "SELECT id, currency, gst_type
                FROM `{$table}`
                WHERE invoice_no IS NULL OR TRIM(invoice_no) = ''
                ORDER BY id ASC";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            error_log('PCS Invoice backfill lookup error: ' . mysqli_error($this->dbConnect));
            return;
        }

        $rows = [];
        while ($row = mysqli_fetch_assoc($result)) {
            $rows[] = $row;
        }
        mysqli_free_result($result);

        $hasCurrency = $this->hasTableColumn($table, 'currency');
        $hasGstType = $this->hasTableColumn($table, 'gst_type');

        foreach ($rows as $row) {
            $currency = $hasCurrency ? trim((string) ($row['currency'] ?? '')) : 'INR';
            $gstType = $hasGstType ? trim((string) ($row['gst_type'] ?? '')) : 'with_gst';
            if ($currency === '') {
                $currency = 'INR';
            }
            if ($gstType === '') {
                $gstType = 'with_gst';
            }

            $invoiceNo = $this->getNextInvoiceNumber($currency, $gstType);
            if (!is_string($invoiceNo) || trim($invoiceNo) === '') {
                continue;
            }

            $escapedNumber = mysqli_real_escape_string($this->dbConnect, $invoiceNo);
            $id = intval($row['id']);
            $updateSql = "UPDATE `{$table}` SET invoice_no = '{$escapedNumber}'
                          WHERE id = {$id}
                            AND (invoice_no IS NULL OR TRIM(invoice_no) = '')";
            if (!mysqli_query($this->dbConnect, $updateSql)) {
                error_log('PCS Invoice backfill update error: ' . mysqli_error($this->dbConnect));
                continue;
            }

            if (!$this->usesWithoutGstNumberSeries($currency, $gstType)) {
                mysqli_query(
                    $this->dbConnect,
                    "DELETE FROM `invoice_number_reuse` WHERE invoice_no = '{$escapedNumber}'"
                );
            }
        }
    }

    /**
     * Maintenance entry point: sync columns, remove legacy triggers and fill
     * any missing invoice numbers. Safe to run repeatedly.
     */
    public function repairInvoiceNumbers()
    {
        $this->ensureInvoiceSchema();
        $this->removeLegacyInvoiceNumberTrigger();
        $this->backfillMissingInvoiceNumbers();
        return true;
    }

    /** Display number from stored invoice_no only (never AUTO_INCREMENT id). */
    public function getDisplayInvoiceNumber(array $invoiceRow)
    {
        $stored = trim((string) ($invoiceRow['invoice_no'] ?? ''));
        if ($stored !== '') {
            return $stored;
        }
        return trim((string) ($invoiceRow['invoice_number'] ?? ''));
    }

    private function appendInvoiceNumber(array $invoiceRow)
    {
        $invoiceRow['invoice_number'] = $this->getDisplayInvoiceNumber($invoiceRow);
        return $invoiceRow;
    }

    /**
     * GST / subtotal line amount. Price is the source of truth when it is greater than
     * stored taxable_value (fixes rows saved as price=6000, taxable_value=6).
     */
    public function resolveItemTaxableAmount(array $item)
    {
        $price = round($this->parseAmount($item['price'] ?? 0), 2);
        $taxableValue = round($this->parseAmount($item['taxable_value'] ?? 0), 2);

        if ($price > 0 && ($taxableValue <= 0 || $taxableValue < $price)) {
            return $price;
        }
        if ($taxableValue > 0) {
            return $taxableValue;
        }
        return $price;
    }

    /** PDF Amount column — stored price. */
    public function resolveItemDisplayPrice(array $item)
    {
        return round($this->parseAmount($item['price'] ?? 0), 2);
    }

    private function parseInvoiceItems($POST)
    {
        $items = [];
        $productCodes = $POST['productCode'] ?? [];
        $productNames = $POST['productName'] ?? [];
        $prices = $POST['price'] ?? [];
        $taxableValues = $POST['taxableValue'] ?? [];
        $itemMonths = $POST['itemMonth'] ?? [];

        $rows = max(
            count($productCodes),
            count($productNames),
            count($prices),
            count($taxableValues),
            count($itemMonths)
        );
        for ($i = 0; $i < $rows; $i++) {
            $name = trim((string) ($productNames[$i] ?? ''));
            $code = trim((string) ($productCodes[$i] ?? ''));
            $price = $this->parseAmount($prices[$i] ?? 0);
            $taxableValue = $this->parseAmount($taxableValues[$i] ?? 0);
            // Price is source of truth for line total (prevents taxable_value=6 with price=6000).
            if ($price > 0) {
                $taxableValue = $price;
            } elseif ($taxableValue <= 0) {
                $taxableValue = 0;
            }
            $itemMonth = $this->normalizeItemMonth($itemMonths[$i] ?? '');

            if ($name === '' && $code === '' && $price <= 0 && $taxableValue <= 0) {
                continue;
            }

            $items[] = [
                'name' => $name,
                'hsn_sac' => $code,
                'price' => $price,
                'taxable_value' => $taxableValue,
                'item_month' => $itemMonth,
            ];
        }

        return $items;
    }

    private function calculateTotals($items, $currency, $gstType)
    {
        $rate = 0;
        foreach ($items as $item) {
            $rate += $this->resolveItemTaxableAmount($item);
        }

        $result = [
            'rate' => round($rate, 2),
            'cgst_tax' => 0,
            'sgst_tax' => 0,
            'cgst_amount' => 0,
            'sgst_amount' => 0,
            'total' => round($rate, 2),
        ];

        if ($currency === 'INR' && $gstType === 'with_gst') {
            $result['cgst_tax'] = 9;
            $result['sgst_tax'] = 9;
            $result['cgst_amount'] = round($rate * 0.09, 2);
            $result['sgst_amount'] = round($rate * 0.09, 2);
            $result['total'] = round($rate + $result['cgst_amount'] + $result['sgst_amount'], 2);
        }

        return $result;
    }

    // Create and Save 
    public function saveInvoice($POST)
    {
        $this->setLastDbError('');
        $this->ensureInvoiceSchema();
        // Best effort: remove legacy triggers that overwrite invoice_no.
        // The number is also re-applied after the INSERT below, so a trigger
        // that cannot be dropped (host permissions) can never win.
        $this->removeLegacyInvoiceNumberTrigger();
        $currency = $this->normalizeCurrency($POST['currency'] ?? 'INR');
        $gstType = $this->normalizeGstType($POST['gst_type'] ?? 'with_gst', $currency);

        $items = $this->parseInvoiceItems($POST);
        $totals = $this->calculateTotals($items, $currency, $gstType);

        $userId = intval($POST['userId'] ?? 0);
        $receiverName = $this->sanitizeString($POST['receiverName'] ?? '');
        $receiverAddress = $this->sanitizeString($POST['receiverAddress'] ?? '');
        $gstNo = $this->sanitizeString($POST['gstNo'] ?? '');
        $panNo = $this->sanitizeString($POST['panNo'] ?? '');
        $supply = $this->sanitizeString($POST['supply'] ?? '');
        $note = $this->sanitizeString($POST['notes'] ?? '');
        $invoiceDate = $this->sanitizeString($this->normalizeInvoiceDateForSave($POST['invoiceDate'] ?? ''));

        $cgstAmount = $totals['cgst_amount'] === null ? 'NULL' : $totals['cgst_amount'];
        $sgstAmount = $totals['sgst_amount'] === null ? 'NULL' : $totals['sgst_amount'];
        $cgstTax = $totals['cgst_tax'] === null ? 'NULL' : $totals['cgst_tax'];
        $sgstTax = $totals['sgst_tax'] === null ? 'NULL' : $totals['sgst_tax'];
        $vatTax = 'NULL';

        $insertColumns = [
            'user_id',
            'receiver_name',
            'receiver_address',
            'gst_no',
            'pan_no',
            'supply',
            'rate',
            'cgst_amount',
            'cgst_tax',
            'sgst_amount',
            'sgst_tax',
            'vat_tax',
            'total',
            'note',
        ];
        $insertValues = [
            "$userId",
            "'$receiverName'",
            "'$receiverAddress'",
            "'$gstNo'",
            "'$panNo'",
            "'$supply'",
            "{$totals['rate']}",
            "$cgstAmount",
            "$cgstTax",
            "$sgstAmount",
            "$sgstTax",
            "$vatTax",
            "{$totals['total']}",
            "'$note'",
        ];
        if ($this->hasTableColumn($this->invoiceOrderTable, 'currency')) {
            $insertColumns[] = 'currency';
            $insertValues[] = "'$currency'";
        }
        if ($this->hasTableColumn($this->invoiceOrderTable, 'gst_type')) {
            $insertColumns[] = 'gst_type';
            $insertValues[] = "'$gstType'";
        }
        if ($this->hasTableColumn($this->invoiceOrderTable, 'invoice_date')) {
            $insertColumns[] = 'invoice_date';
            $insertValues[] = "'$invoiceDate'";
        }
        if (!$this->hasTableColumn($this->invoiceOrderTable, 'invoice_no')) {
            $this->setLastDbError('Missing invoice_no column. Run check_db.php or save again after schema sync.');
            return false;
        }
        $nextInvoiceNo = $this->getNextInvoiceNumber($currency, $gstType);
        if (!is_string($nextInvoiceNo) || trim($nextInvoiceNo) === '') {
            if ($this->getLastDbError() === '') {
                $this->setLastDbError('Unable to generate the next invoice number.');
            }
            return false;
        }
        $nextInvoiceNo = $this->sanitizeString($nextInvoiceNo);
        $insertColumns[] = 'invoice_no';
        $insertValues[] = "'$nextInvoiceNo'";

        $sqlInsert = "INSERT INTO " . $this->invoiceOrderTable . " 
            (" . implode(', ', $insertColumns) . ")
            VALUES (" . implode(', ', $insertValues) . ")";

        if (!mysqli_query($this->dbConnect, $sqlInsert)) {
            $this->setLastDbError('Save failed: ' . mysqli_error($this->dbConnect));
            error_log('PCS Invoice saveInvoice error: ' . mysqli_error($this->dbConnect) . ' SQL=' . $sqlInsert);
            return false;
        }
        $lastInsertId = mysqli_insert_id($this->dbConnect);

        // Re-apply the number generated by PHP. This guarantees the stored
        // number even if a legacy trigger fired during INSERT and could not
        // be dropped.
        $forceNumberSql = "UPDATE {$this->invoiceOrderTable}
                           SET invoice_no = '{$nextInvoiceNo}'
                           WHERE id = '" . intval($lastInsertId) . "'";
        if (!mysqli_query($this->dbConnect, $forceNumberSql)) {
            error_log('PCS Invoice could not apply the generated invoice number: ' . mysqli_error($this->dbConnect));
        }

        if (!$this->usesWithoutGstNumberSeries($currency, $gstType)) {
            $escapedInvoiceNo = mysqli_real_escape_string($this->dbConnect, $nextInvoiceNo);
            $consumeSql = "DELETE FROM `invoice_number_reuse` WHERE invoice_no = '{$escapedInvoiceNo}'";
            if (!mysqli_query($this->dbConnect, $consumeSql)) {
                error_log('PCS Invoice could not consume reused invoice number: ' . mysqli_error($this->dbConnect));
            }
        }

        $receiverInitials = '';
        foreach (explode(' ', strtoupper($receiverName)) as $word) {
            if ($word !== '') {
                $receiverInitials .= $word[0];
            }
        }
        $receiverCode = $receiverInitials . str_pad($lastInsertId, 3, '0', STR_PAD_LEFT);

        $updateQuery = "UPDATE " . $this->invoiceOrderTable . " SET receiver_id = '$receiverCode' WHERE id = '$lastInsertId'";
        if (!mysqli_query($this->dbConnect, $updateQuery)) {
            $this->setLastDbError('Save failed while setting receiver code: ' . mysqli_error($this->dbConnect));
            error_log('PCS Invoice saveInvoice receiver_id update error: ' . mysqli_error($this->dbConnect));
            return false;
        }

        // Keep the client master in sync. A failure here must never lose the
        // invoice that was just saved.
        try {
            $this->upsertInvoiceClient(
                $userId,
                $receiverName,
                $receiverAddress,
                $gstNo,
                $panNo,
                $supply,
                $lastInsertId
            );
        } catch (\Throwable $e) {
            error_log('PCS Invoice client sync warning: ' . $e->getMessage());
        }

        $monthColumn = $this->getInvoiceItemMonthColumnName();
        foreach ($items as $item) {
            $itemName = $this->sanitizeString($item['name']);
            $itemCode = $this->sanitizeString($item['hsn_sac']);
            $itemPrice = floatval($item['price']);
            $itemTaxable = floatval($item['taxable_value']);
            $itemMonth = $this->sanitizeString($item['item_month'] ?? '');

            $itemColumns = ['order_id', 'hsn_sac', 'name', 'price', 'taxable_value'];
            $itemValues = ["$lastInsertId", "'$itemCode'", "'$itemName'", "$itemPrice", "$itemTaxable"];
            if ($monthColumn !== '') {
                $itemColumns[] = $monthColumn;
                $itemValues[] = "'$itemMonth'";
            }
            $sqlInsertItem = "INSERT INTO " . $this->invoiceOrderItemTable . "
                (" . implode(', ', $itemColumns) . ")
                VALUES (" . implode(', ', $itemValues) . ")";
            if (!mysqli_query($this->dbConnect, $sqlInsertItem)) {
                $this->setLastDbError('Save failed while inserting item: ' . mysqli_error($this->dbConnect));
                error_log('PCS Invoice saveInvoice item insert error: ' . mysqli_error($this->dbConnect) . ' SQL=' . $sqlInsertItem);
                return false;
            }
        }
        return intval($lastInsertId);
    }

    // Edit and Update(Save)
    public function updateInvoice($POST)
    {
        $this->setLastDbError('');
        $this->ensureInvoiceSchema();
        if (empty($POST['invoiceId'])) {
            $this->setLastDbError('Missing invoice ID.');
            return false;
        }

        $invoiceId = intval($POST['invoiceId']);
        $currency = $this->normalizeCurrency($POST['currency'] ?? 'INR');
        $gstType = $this->normalizeGstType($POST['gst_type'] ?? 'with_gst', $currency);

        $items = $this->parseInvoiceItems($POST);
        $totals = $this->calculateTotals($items, $currency, $gstType);

        $userId = intval($POST['userId'] ?? 0);
        $receiverName = $this->sanitizeString($POST['receiverName'] ?? '');
        $receiverAddress = $this->sanitizeString($POST['receiverAddress'] ?? '');
        $gstNo = $this->sanitizeString($POST['gstNo'] ?? '');
        $panNo = $this->sanitizeString($POST['panNo'] ?? '');
        $supply = $this->sanitizeString($POST['supply'] ?? '');
        $note = $this->sanitizeString($POST['notes'] ?? '');
        $invoiceDate = $this->sanitizeString($this->normalizeInvoiceDateForSave($POST['invoiceDate'] ?? ''));

        $receiverInitials = '';
        foreach (explode(' ', strtoupper($receiverName)) as $word) {
            if ($word !== '') {
                $receiverInitials .= $word[0];
            }
        }
        $receiverId = $receiverInitials . str_pad($invoiceId, 3, '0', STR_PAD_LEFT);

        $cgstAmount = $totals['cgst_amount'] === null ? 'NULL' : $totals['cgst_amount'];
        $sgstAmount = $totals['sgst_amount'] === null ? 'NULL' : $totals['sgst_amount'];
        $cgstTax = $totals['cgst_tax'] === null ? 'NULL' : $totals['cgst_tax'];
        $sgstTax = $totals['sgst_tax'] === null ? 'NULL' : $totals['sgst_tax'];
        $vatTax = 'NULL';

        $setParts = [
            "user_id = $userId",
            "receiver_id = '$receiverId'",
            "receiver_name = '$receiverName'",
            "receiver_address = '$receiverAddress'",
            "gst_no = '$gstNo'",
            "pan_no = '$panNo'",
            "supply = '$supply'",
            "rate = {$totals['rate']}",
            "cgst_tax = $cgstTax",
            "sgst_tax = $sgstTax",
            "cgst_amount = $cgstAmount",
            "sgst_amount = $sgstAmount",
            "vat_tax = $vatTax",
            "total = {$totals['total']}",
            "note = '$note'",
        ];
        if ($this->hasTableColumn($this->invoiceOrderTable, 'currency')) {
            $setParts[] = "currency = '$currency'";
        }
        if ($this->hasTableColumn($this->invoiceOrderTable, 'gst_type')) {
            $setParts[] = "gst_type = '$gstType'";
        }
        if ($this->hasTableColumn($this->invoiceOrderTable, 'invoice_date')) {
            $setParts[] = "invoice_date = '$invoiceDate'";
        }

        $sqlUpdate = "UPDATE {$this->invoiceOrderTable} SET 
                " . implode(",\n                ", $setParts) . "
            WHERE id = $invoiceId";

        if (!mysqli_query($this->dbConnect, $sqlUpdate)) {
            $this->setLastDbError('Update failed: ' . mysqli_error($this->dbConnect));
            error_log('PCS Invoice updateInvoice order update error: ' . mysqli_error($this->dbConnect) . ' SQL=' . $sqlUpdate);
            return false;
        }

        $this->deleteInvoiceItems($invoiceId);

        $monthColumn = $this->getInvoiceItemMonthColumnName();
        foreach ($items as $item) {
            $itemName = $this->sanitizeString($item['name']);
            $itemCode = $this->sanitizeString($item['hsn_sac']);
            $itemPrice = floatval($item['price']);
            $itemTaxable = floatval($item['taxable_value']);
            $itemMonth = $this->sanitizeString($item['item_month'] ?? '');

            $itemColumns = ['order_id', 'name', 'hsn_sac', 'price', 'taxable_value'];
            $itemValues = ["$invoiceId", "'$itemName'", "'$itemCode'", "$itemPrice", "$itemTaxable"];
            if ($monthColumn !== '') {
                $itemColumns[] = $monthColumn;
                $itemValues[] = "'$itemMonth'";
            }
            $sqlInsertItem = "INSERT INTO {$this->invoiceOrderItemTable} 
                (" . implode(', ', $itemColumns) . ")
                VALUES (" . implode(', ', $itemValues) . ")";

            if (!mysqli_query($this->dbConnect, $sqlInsertItem)) {
                $this->setLastDbError('Item save failed: ' . mysqli_error($this->dbConnect));
                error_log('PCS Invoice updateInvoice item insert error: ' . mysqli_error($this->dbConnect) . ' SQL=' . $sqlInsertItem);
                return false;
            }
        }

        // Keep the client master in sync with edited customer details.
        try {
            $this->upsertInvoiceClient(
                $userId,
                $receiverName,
                $receiverAddress,
                $gstNo,
                $panNo,
                $supply,
                $invoiceId
            );
        } catch (\Throwable $e) {
            error_log('PCS Invoice client sync warning: ' . $e->getMessage());
        }

        return true;
    }

    /** Shared WHERE clause for invoice list filters (month/date/currency/gst_type). */
    private function buildInvoiceListWhere($filters = [])
    {
        $userId = intval($this->getCurrentUserId());
        $whereClauses = ["user_id = '$userId'"];

        if (!empty($filters['month'])) {
            $month = intval($filters['month']);
            if ($month >= 1 && $month <= 12) {
                $whereClauses[] = "MONTH(created_at) = $month";
            }
        }

        if (!empty($filters['date'])) {
            $date = trim((string) $filters['date']);
            $dateObject = DateTime::createFromFormat('Y-m-d', $date);
            if ($dateObject && $dateObject->format('Y-m-d') === $date) {
                $whereClauses[] = "DATE(created_at) = '$date'";
            }
        }

        if (!empty($filters['currency'])) {
            $currency = strtoupper(trim((string) $filters['currency']));
            if (in_array($currency, ['INR', 'USD'], true)) {
                $whereClauses[] = "currency = '$currency'";
            }
        }

        if (!empty($filters['gst_type']) && (!empty($filters['currency']) && strtoupper((string) $filters['currency']) === 'INR')) {
            $gstType = strtolower(trim((string) $filters['gst_type']));
            if (in_array($gstType, ['with_gst', 'without_gst'], true)) {
                $whereClauses[] = "gst_type = '$gstType'";
            }
        }

        return implode(' AND ', $whereClauses);
    }

    public function getInvoiceList($filters = [], $page = 1, $perPage = 6)
    {
        $where = $this->buildInvoiceListWhere($filters);

        // Get total count
        $countQuery = "SELECT COUNT(*) as total FROM {$this->invoiceOrderTable} WHERE $where";
        $countResult = $this->getData($countQuery);
        $total = $countResult[0]['total'] ?? 0;

        // Get paged data
        $offset = ($page - 1) * $perPage;
        $sqlQuery = "SELECT * FROM {$this->invoiceOrderTable} WHERE $where ORDER BY created_at DESC LIMIT $offset, $perPage";
        $invoices = $this->getData($sqlQuery);
        foreach ($invoices as $index => $row) {
            $invoices[$index] = $this->appendInvoiceNumber($row);
        }

        return [
            'invoices' => $invoices,
            'total' => $total,
            'totalPages' => ceil($total / $perPage),
            'currentPage' => $page
        ];
    }

    /** All invoices matching the active list filters, in list order (for Excel export). */
    public function getInvoicesForExport($filters = [])
    {
        $where = $this->buildInvoiceListWhere($filters);
        $sqlQuery = "SELECT * FROM {$this->invoiceOrderTable} WHERE $where ORDER BY created_at DESC, id DESC";
        $invoices = $this->getData($sqlQuery);
        foreach ($invoices as $index => $row) {
            $invoices[$index] = $this->appendInvoiceNumber($row);
        }
        return $invoices;
    }

    /**
     * Distinct HSN/SAC codes for each invoice, keyed by order id.
     * Codes keep the order the items were entered in.
     */
    public function getHsnSacMapForInvoices($invoiceIds)
    {
        $ids = [];
        foreach ((array) $invoiceIds as $invoiceId) {
            $invoiceId = intval($invoiceId);
            if ($invoiceId > 0) {
                $ids[$invoiceId] = $invoiceId;
            }
        }
        if (empty($ids)) {
            return [];
        }

        $idList = implode(',', array_values($ids));
        $sqlQuery = "SELECT order_id, hsn_sac FROM {$this->invoiceOrderItemTable} 
            WHERE order_id IN ($idList) ORDER BY order_id ASC, id ASC";
        $rows = $this->getData($sqlQuery);

        $map = [];
        foreach ($rows as $row) {
            $orderId = intval($row['order_id'] ?? 0);
            $code = trim((string) ($row['hsn_sac'] ?? ''));
            if ($orderId <= 0 || $code === '') {
                continue;
            }
            if (!isset($map[$orderId])) {
                $map[$orderId] = [];
            }
            if (!in_array($code, $map[$orderId], true)) {
                $map[$orderId][] = $code;
            }
        }

        $result = [];
        foreach ($map as $orderId => $codes) {
            $result[$orderId] = implode(', ', $codes);
        }
        return $result;
    }
    
    public function getInvoice($invoiceId)
    {
        $userId = $this->getCurrentUserId();
        $invoiceId = intval($invoiceId);
        if ($userId === 0 || $invoiceId === 0) {
            return [];
        }

        $sqlQuery = "SELECT * FROM {$this->invoiceOrderTable} WHERE user_id = '$userId' AND id = '$invoiceId'";
        $result = mysqli_query($this->dbConnect, $sqlQuery);
        if (!$result) {
            trigger_error('Error in getInvoice: ' . mysqli_error($this->dbConnect), E_USER_WARNING);
            return [];
        }
        $invoice = mysqli_fetch_array($result, MYSQLI_ASSOC) ?: [];
        return $this->appendInvoiceNumber($invoice);
    }
    
    public function getInvoiceItems($invoiceId)
    {
        $monthColumn = $this->getInvoiceItemMonthColumnName();
        if ($monthColumn !== '') {
            $sqlQuery = "SELECT *, {$monthColumn} AS item_month FROM {$this->invoiceOrderItemTable} WHERE order_id = '$invoiceId' ORDER BY id ASC";
        } else {
            $sqlQuery = "SELECT *, '' AS item_month FROM {$this->invoiceOrderItemTable} WHERE order_id = '$invoiceId' ORDER BY id ASC";
        }
        return $this->getData($sqlQuery);
    }

    public function deleteInvoiceItems($invoiceId)
    {
        $invoiceId = intval($invoiceId);
        $sqlQuery = "DELETE FROM {$this->invoiceOrderItemTable} WHERE order_id = '$invoiceId'";
        $result = mysqli_query($this->dbConnect, $sqlQuery);
        if (!$result) {
            die("Delete Error: " . mysqli_error($this->dbConnect));
        }
    }
    
    public function deleteInvoice($invoiceId)
    {
        $this->setLastDbError('');
        $this->ensureInvoiceSchema();
        $invoiceId = intval($invoiceId);
        $invoiceQuery = "SELECT invoice_no FROM {$this->invoiceOrderTable} WHERE id = '$invoiceId' LIMIT 1";
        $invoiceResult = mysqli_query($this->dbConnect, $invoiceQuery);
        if (!$invoiceResult) {
            $this->setLastDbError('Unable to read invoice before deletion: ' . mysqli_error($this->dbConnect));
            error_log('PCS Invoice deleteInvoice lookup error: ' . mysqli_error($this->dbConnect));
            return 0;
        }
        $invoiceRow = mysqli_fetch_assoc($invoiceResult);
        mysqli_free_result($invoiceResult);

        $invoiceNo = trim((string) ($invoiceRow['invoice_no'] ?? ''));
        if (preg_match('/^PCS[0-9]+$/', $invoiceNo)) {
            $escapedInvoiceNo = mysqli_real_escape_string($this->dbConnect, $invoiceNo);
            $reserveSql = "INSERT IGNORE INTO `invoice_number_reuse` (`invoice_no`) VALUES ('{$escapedInvoiceNo}')";
            if (!mysqli_query($this->dbConnect, $reserveSql)) {
                $this->setLastDbError('Unable to reserve the deleted GST invoice number: ' . mysqli_error($this->dbConnect));
                error_log('PCS Invoice deleteInvoice reserve error: ' . mysqli_error($this->dbConnect));
                return 0;
            }
        }

        $this->deleteInvoiceItems($invoiceId);
        $sqlQuery = "DELETE FROM {$this->invoiceOrderTable} WHERE id = '$invoiceId'";
        $result = mysqli_query($this->dbConnect, $sqlQuery);
        if (!$result) {
            $this->setLastDbError('Unable to delete invoice: ' . mysqli_error($this->dbConnect));
            error_log('PCS Invoice deleteInvoice error: ' . mysqli_error($this->dbConnect));
        }
        return $result ? 1 : 0;
    }

    // 📊 For Dashboard 
    public function getTotalInvoices()
    {
        $userId = $this->getCurrentUserId();
        $sql = "SELECT COUNT(*) as total FROM {$this->invoiceOrderTable} WHERE user_id = '$userId'";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            trigger_error('Error in getTotalInvoices: ' . mysqli_error($this->dbConnect), E_USER_WARNING);
            return 0;
        }
        return intval(mysqli_fetch_assoc($result)['total'] ?? 0);
    }

    public function getTotalCustomers()
    {
        $userId = $this->getCurrentUserId();
        $sql = "SELECT COUNT(DISTINCT receiver_name) as total_customers FROM {$this->invoiceOrderTable} WHERE user_id = '$userId'";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            trigger_error('Error in getTotalCustomers: ' . mysqli_error($this->dbConnect), E_USER_WARNING);
            return 0;
        }
        return intval(mysqli_fetch_assoc($result)['total_customers'] ?? 0);
    }

    public function getTotalBilledAmount()
    {
        $userId = $this->getCurrentUserId();
        $sql = "SELECT SUM(total) as total_billed FROM {$this->invoiceOrderTable} WHERE user_id = '$userId'";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            trigger_error('Error in getTotalBilledAmount: ' . mysqli_error($this->dbConnect), E_USER_WARNING);
            return 0;
        }
        return floatval(mysqli_fetch_assoc($result)['total_billed'] ?? 0);
    }

    public function getInvoicesByCurrency()
    {
        $userId = $this->getCurrentUserId();
        $currencyStats = ['INR' => 0, 'USD' => 0];
        $sql = "SELECT currency, COUNT(*) as count FROM {$this->invoiceOrderTable} WHERE user_id = '$userId' GROUP BY currency";
        $result = mysqli_query($this->dbConnect, $sql);
        if (!$result) {
            trigger_error('Error in getInvoicesByCurrency: ' . mysqli_error($this->dbConnect), E_USER_WARNING);
            return $currencyStats;
        }
        while ($row = mysqli_fetch_assoc($result)) {
            $key = strtoupper(trim((string)($row['currency'] ?? '')));
            if ($key === 'USD' || $key === 'INR') {
                $currencyStats[$key] = intval($row['count']);
            }
        }
        return $currencyStats;
    }

    public function getRecentInvoices($limit = 3)
    {
        $userId = $this->getCurrentUserId();
        $limit = intval($limit);
        if ($limit <= 0) {
            $limit = 3;
        }
        $sql = "SELECT * FROM {$this->invoiceOrderTable} WHERE user_id = '$userId' ORDER BY created_at DESC LIMIT $limit";
        $invoices = $this->getData($sql);
        foreach ($invoices as $index => $row) {
            $invoices[$index] = $this->appendInvoiceNumber($row);
        }
        return $invoices;
    }

    public function getTopReceivers($limit = 3)
    {
        $userId = $this->getCurrentUserId();
        $limit = intval($limit);
        if ($limit <= 0) {
            $limit = 3;
        }
        $sql = "SELECT receiver_name, COUNT(*) as count FROM {$this->invoiceOrderTable} WHERE user_id = '$userId' GROUP BY receiver_name ORDER BY count DESC LIMIT $limit";
        return $this->getData($sql);
    }

    /**
     * Stable identity for a client master row. The customer name is the key
     * so the same client never appears twice in View Clients; PAN/GST are
     * still used to find and merge an existing row.
     */
    private function buildInvoiceClientKey($receiverName, $gstNo, $panNo)
    {
        return 'NAME:' . strtoupper(trim((string) $receiverName));
    }

    /** SQL version of buildInvoiceClientKey() so backfill matches PHP upserts. */
    private function invoiceClientKeySql($alias)
    {
        $prefix = $alias !== '' ? $alias . '.' : '';
        return "CONCAT('NAME:', UPPER(TRIM(IFNULL({$prefix}receiver_name, ''))))";
    }

    private function findInvoiceClientId($userId, $receiverName, $gstNo, $panNo)
    {
        $lookups = [];
        if (trim((string) $panNo) !== '') {
            $lookups[] = ['pan_no', strtoupper(trim((string) $panNo))];
        }
        if (trim((string) $gstNo) !== '') {
            $lookups[] = ['gst_no', strtoupper(trim((string) $gstNo))];
        }
        if (trim((string) $receiverName) !== '') {
            $lookups[] = ['receiver_name', strtoupper(trim((string) $receiverName))];
        }

        foreach ($lookups as $lookup) {
            $column = $lookup[0];
            $value = $lookup[1];
            $sql = "SELECT id FROM `{$this->invoiceClientTable}`
                    WHERE user_id = ? AND UPPER(TRIM(`{$column}`)) = ?
                    LIMIT 1";
            $stmt = mysqli_prepare($this->dbConnect, $sql);
            if (!$stmt) {
                continue;
            }
            mysqli_stmt_bind_param($stmt, 'is', $userId, $value);
            if (mysqli_stmt_execute($stmt)) {
                mysqli_stmt_bind_result($stmt, $foundId);
                $foundId = 0;
                if (mysqli_stmt_fetch($stmt)) {
                    mysqli_stmt_close($stmt);
                    return intval($foundId);
                }
            }
            mysqli_stmt_close($stmt);
        }

        return 0;
    }

    private function findInvoiceClientIdByKey($userId, $clientKey)
    {
        $sql = "SELECT id FROM `{$this->invoiceClientTable}`
                WHERE user_id = ? AND client_key = ?
                LIMIT 1";
        $stmt = mysqli_prepare($this->dbConnect, $sql);
        if (!$stmt) {
            return 0;
        }
        mysqli_stmt_bind_param($stmt, 'is', $userId, $clientKey);
        $foundId = 0;
        if (mysqli_stmt_execute($stmt)) {
            mysqli_stmt_bind_result($stmt, $foundId);
            if (!mysqli_stmt_fetch($stmt)) {
                $foundId = 0;
            }
        }
        mysqli_stmt_close($stmt);
        return intval($foundId);
    }

    private function deleteInvoiceClientRow($userId, $clientId)
    {
        $sql = "DELETE FROM `{$this->invoiceClientTable}` WHERE id = ? AND user_id = ?";
        $stmt = mysqli_prepare($this->dbConnect, $sql);
        if (!$stmt) {
            return;
        }
        mysqli_stmt_bind_param($stmt, 'ii', $clientId, $userId);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    }

    /**
     * Insert or refresh one customer in the client master. Runs after every
     * invoice save/edit; failures never block the invoice itself.
     */
    private function upsertInvoiceClient($userId, $receiverName, $receiverAddress, $gstNo, $panNo, $supply, $invoiceId)
    {
        $userId = intval($userId);
        $receiverName = trim((string) $receiverName);
        if ($userId <= 0 || $receiverName === '') {
            return;
        }
        if (!$this->hasTableColumn($this->invoiceClientTable, 'client_key')) {
            return;
        }

        $receiverAddress = (string) $receiverAddress;
        $gstNo = trim((string) $gstNo);
        $panNo = trim((string) $panNo);
        $supply = trim((string) $supply);
        $invoiceId = intval($invoiceId);

        $clientKey = $this->buildInvoiceClientKey($receiverName, $gstNo, $panNo);
        $existingId = $this->findInvoiceClientId($userId, $receiverName, $gstNo, $panNo);
        $keyOwnerId = $this->findInvoiceClientIdByKey($userId, $clientKey);

        if ($existingId > 0 && $keyOwnerId > 0 && $existingId !== $keyOwnerId) {
            // The customer is stored under an older identity (for example
            // before a PAN was added). Keep the row that owns the new key.
            $this->deleteInvoiceClientRow($userId, $existingId);
            $existingId = $keyOwnerId;
        }
        if ($existingId <= 0) {
            $existingId = $keyOwnerId;
        }

        if ($existingId > 0) {
            $sql = "UPDATE `{$this->invoiceClientTable}`
                    SET client_key = ?, receiver_name = ?, receiver_address = ?,
                        gst_no = ?, pan_no = ?, supply = ?, last_invoice_id = ?,
                        updated_at = NOW()
                    WHERE id = ? AND user_id = ?";
            $stmt = mysqli_prepare($this->dbConnect, $sql);
            if (!$stmt) {
                return;
            }
            mysqli_stmt_bind_param($stmt, 'ssssssiii', $clientKey, $receiverName, $receiverAddress, $gstNo, $panNo, $supply, $invoiceId, $existingId, $userId);
            mysqli_stmt_execute($stmt);
            mysqli_stmt_close($stmt);
            return;
        }

        $sql = "INSERT INTO `{$this->invoiceClientTable}`
                (user_id, client_key, receiver_name, receiver_address, gst_no, pan_no, supply, last_invoice_id)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE
                    receiver_name = VALUES(receiver_name),
                    receiver_address = VALUES(receiver_address),
                    gst_no = VALUES(gst_no),
                    pan_no = VALUES(pan_no),
                    supply = VALUES(supply),
                    last_invoice_id = VALUES(last_invoice_id),
                    updated_at = NOW()";
        $stmt = mysqli_prepare($this->dbConnect, $sql);
        if (!$stmt) {
            return;
        }
        mysqli_stmt_bind_param($stmt, 'issssssi', $userId, $clientKey, $receiverName, $receiverAddress, $gstNo, $panNo, $supply, $invoiceId);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    }

    /**
     * Rebuild the client master from invoice history. $userId = 0 means every
     * user. Safe to run repeatedly.
     */
    public function backfillInvoiceClients($userId = 0)
    {
        if (!$this->hasTableColumn($this->invoiceClientTable, 'client_key')) {
            return false;
        }

        $userId = intval($userId);
        $outerUserFilter = $userId > 0 ? " AND io.user_id = {$userId}" : '';
        $innerUserFilter = $userId > 0 ? " AND i.user_id = {$userId}" : '';
        $keyOuter = $this->invoiceClientKeySql('io');
        $keyInner = $this->invoiceClientKeySql('i');

        $sql = "INSERT INTO `{$this->invoiceClientTable}`
                (user_id, client_key, receiver_name, receiver_address, gst_no, pan_no, supply, last_invoice_id)
                SELECT io.user_id, {$keyOuter}, io.receiver_name, io.receiver_address,
                       io.gst_no, io.pan_no, io.supply, io.id
                FROM `{$this->invoiceOrderTable}` io
                INNER JOIN (
                    SELECT i.user_id, {$keyInner} AS client_key, MAX(i.id) AS latest_id
                    FROM `{$this->invoiceOrderTable}` i
                    WHERE TRIM(IFNULL(i.receiver_name, '')) <> ''{$innerUserFilter}
                    GROUP BY i.user_id, client_key
                ) latest ON latest.latest_id = io.id
                WHERE 1 = 1{$outerUserFilter}
                ON DUPLICATE KEY UPDATE
                    receiver_name = VALUES(receiver_name),
                    receiver_address = VALUES(receiver_address),
                    gst_no = VALUES(gst_no),
                    pan_no = VALUES(pan_no),
                    supply = VALUES(supply),
                    last_invoice_id = VALUES(last_invoice_id),
                    updated_at = NOW()";

        try {
            if (!mysqli_query($this->dbConnect, $sql)) {
                error_log('PCS Invoice client backfill warning: ' . mysqli_error($this->dbConnect));
                return false;
            }
        } catch (\mysqli_sql_exception $e) {
            error_log('PCS Invoice client backfill warning: ' . $e->getMessage());
            return false;
        }

        return true;
    }

    private function ensureUserInvoiceClients($userId)
    {
        $userId = intval($userId);
        if ($userId <= 0 || !$this->hasTableColumn($this->invoiceClientTable, 'client_key')) {
            return;
        }

        $sql = "SELECT COUNT(*) FROM `{$this->invoiceClientTable}` WHERE user_id = ?";
        $stmt = mysqli_prepare($this->dbConnect, $sql);
        if (!$stmt) {
            return;
        }
        mysqli_stmt_bind_param($stmt, 'i', $userId);
        $count = 0;
        if (mysqli_stmt_execute($stmt)) {
            mysqli_stmt_bind_result($stmt, $count);
            mysqli_stmt_fetch($stmt);
        }
        mysqli_stmt_close($stmt);

        if (intval($count) <= 0) {
            $this->backfillInvoiceClients($userId);
        }
    }

    /** Legacy View Clients source, used only when the client table is unavailable. */
    private function getClientListFromInvoiceHistory($userId, $search, $page, $perPage)
    {
        $page = max(1, intval($page));
        $perPage = max(1, intval($perPage));
        $search = trim((string) $search);
        $hasSearch = $search !== '';
        $searchLike = '%' . $search . '%';

        $uniqueExpr = "CASE
            WHEN TRIM(IFNULL(pan_no, '')) <> '' THEN CONCAT('PAN:', UPPER(TRIM(pan_no)))
            ELSE CONCAT(
                'ALT:',
                UPPER(TRIM(IFNULL(receiver_name, ''))), '|',
                UPPER(TRIM(IFNULL(gst_no, ''))), '|',
                UPPER(TRIM(IFNULL(receiver_address, '')))
            )
        END";

        $baseWhere = "user_id = ?";
        if ($hasSearch) {
            $baseWhere .= " AND (
                receiver_name LIKE ?
                OR gst_no LIKE ?
                OR pan_no LIKE ?
            )";
        }

        $countSql = "SELECT COUNT(*) AS total_clients FROM (
                SELECT 1
                FROM {$this->invoiceOrderTable}
                WHERE $baseWhere
                GROUP BY $uniqueExpr
            ) dedup";
        $countStmt = mysqli_prepare($this->dbConnect, $countSql);
        if (!$countStmt) {
            return ['clients' => [], 'total' => 0, 'totalPages' => 1, 'currentPage' => 1];
        }
        if ($hasSearch) {
            mysqli_stmt_bind_param($countStmt, 'isss', $userId, $searchLike, $searchLike, $searchLike);
        } else {
            mysqli_stmt_bind_param($countStmt, 'i', $userId);
        }
        mysqli_stmt_execute($countStmt);
        $totalClients = 0;
        mysqli_stmt_bind_result($countStmt, $totalClients);
        mysqli_stmt_fetch($countStmt);
        mysqli_stmt_close($countStmt);

        $total = intval($totalClients);
        $totalPages = max(1, (int) ceil($total / $perPage));
        if ($page > $totalPages) {
            $page = $totalPages;
        }
        $offset = ($page - 1) * $perPage;

        $listSql = "SELECT io.receiver_name, io.receiver_address, io.gst_no, io.pan_no, io.created_at
            FROM {$this->invoiceOrderTable} io
            INNER JOIN (
                SELECT MAX(id) AS latest_id
                FROM {$this->invoiceOrderTable}
                WHERE $baseWhere
                GROUP BY $uniqueExpr
            ) dedup ON dedup.latest_id = io.id
            ORDER BY io.created_at DESC, io.id DESC
            LIMIT ?, ?";
        $listStmt = mysqli_prepare($this->dbConnect, $listSql);
        if (!$listStmt) {
            return ['clients' => [], 'total' => $total, 'totalPages' => $totalPages, 'currentPage' => $page];
        }
        if ($hasSearch) {
            mysqli_stmt_bind_param($listStmt, 'isssii', $userId, $searchLike, $searchLike, $searchLike, $offset, $perPage);
        } else {
            mysqli_stmt_bind_param($listStmt, 'iii', $userId, $offset, $perPage);
        }
        mysqli_stmt_execute($listStmt);
        mysqli_stmt_bind_result($listStmt, $receiverName, $receiverAddress, $gstNo, $panNo, $createdAt);

        $clients = [];
        while (mysqli_stmt_fetch($listStmt)) {
            $clients[] = [
                'receiver_name' => (string) $receiverName,
                'receiver_address' => (string) $receiverAddress,
                'gst_no' => (string) $gstNo,
                'pan_no' => (string) $panNo,
                'created_at' => (string) $createdAt
            ];
        }
        mysqli_stmt_close($listStmt);

        return [
            'clients' => $clients,
            'total' => $total,
            'totalPages' => $totalPages,
            'currentPage' => $page
        ];
    }

    public function getClientList($search = '', $page = 1, $perPage = 10)
    {
        $userId = $this->getCurrentUserId();
        if ($userId <= 0) {
            return [
                'clients' => [],
                'total' => 0,
                'totalPages' => 1,
                'currentPage' => 1
            ];
        }

        $this->ensureInvoiceSchema();
        if (!$this->hasTableColumn($this->invoiceClientTable, 'client_key')) {
            return $this->getClientListFromInvoiceHistory($userId, $search, $page, $perPage);
        }

        try {
            $this->ensureUserInvoiceClients($userId);
        } catch (\mysqli_sql_exception $e) {
            error_log('PCS Invoice client list warning: ' . $e->getMessage());
        }

        $page = max(1, intval($page));
        $perPage = max(1, intval($perPage));
        $search = trim((string) $search);
        $hasSearch = $search !== '';
        $searchLike = '%' . $search . '%';

        $baseWhere = "user_id = ?";
        if ($hasSearch) {
            $baseWhere .= " AND (
                receiver_name LIKE ?
                OR gst_no LIKE ?
                OR pan_no LIKE ?
            )";
        }

        $countSql = "SELECT COUNT(*) AS total_clients
                     FROM `{$this->invoiceClientTable}`
                     WHERE $baseWhere";
        $countStmt = mysqli_prepare($this->dbConnect, $countSql);
        if (!$countStmt) {
            return [
                'clients' => [],
                'total' => 0,
                'totalPages' => 1,
                'currentPage' => 1
            ];
        }
        if ($hasSearch) {
            mysqli_stmt_bind_param($countStmt, 'isss', $userId, $searchLike, $searchLike, $searchLike);
        } else {
            mysqli_stmt_bind_param($countStmt, 'i', $userId);
        }
        mysqli_stmt_execute($countStmt);
        $totalClients = 0;
        mysqli_stmt_bind_result($countStmt, $totalClients);
        mysqli_stmt_fetch($countStmt);
        mysqli_stmt_close($countStmt);

        $total = intval($totalClients);
        $totalPages = max(1, (int) ceil($total / $perPage));
        if ($page > $totalPages) {
            $page = $totalPages;
        }
        $offset = ($page - 1) * $perPage;

        $listSql = "SELECT receiver_name, receiver_address, gst_no, pan_no, created_at
                    FROM `{$this->invoiceClientTable}`
                    WHERE $baseWhere
                    ORDER BY updated_at DESC, id DESC
                    LIMIT ?, ?";
        $listStmt = mysqli_prepare($this->dbConnect, $listSql);
        if (!$listStmt) {
            return [
                'clients' => [],
                'total' => $total,
                'totalPages' => $totalPages,
                'currentPage' => $page
            ];
        }
        if ($hasSearch) {
            mysqli_stmt_bind_param($listStmt, 'isssii', $userId, $searchLike, $searchLike, $searchLike, $offset, $perPage);
        } else {
            mysqli_stmt_bind_param($listStmt, 'iii', $userId, $offset, $perPage);
        }
        mysqli_stmt_execute($listStmt);
        mysqli_stmt_bind_result($listStmt, $receiverName, $receiverAddress, $gstNo, $panNo, $createdAt);

        $clients = [];
        while (mysqli_stmt_fetch($listStmt)) {
            $clients[] = [
                'receiver_name' => (string) $receiverName,
                'receiver_address' => (string) $receiverAddress,
                'gst_no' => (string) $gstNo,
                'pan_no' => (string) $panNo,
                'created_at' => (string) $createdAt
            ];
        }
        mysqli_stmt_close($listStmt);

        return [
            'clients' => $clients,
            'total' => $total,
            'totalPages' => $totalPages,
            'currentPage' => $page
        ];
    }

    public function getGraphData($days = 10)
    {
        $userId = $this->getCurrentUserId();
        $days = intval($days);
        if ($days <= 0) {
            $days = 10;
        }
        $sql = "SELECT DATE(created_at) as date, SUM(total) as total FROM {$this->invoiceOrderTable} WHERE user_id = '$userId' GROUP BY DATE(created_at) ORDER BY date DESC LIMIT $days";
        return $this->getData($sql);
    }

    public function getCustomerSuggestions($searchTerm, $limit = 8)
    {
        $userId = $this->getCurrentUserId();
        if ($userId <= 0) {
            return [];
        }

        $searchTerm = trim((string) $searchTerm);
        if ($searchTerm === '') {
            return [];
        }

        $limit = intval($limit);
        if ($limit <= 0 || $limit > 20) {
            $limit = 8;
        }

        $like = '%' . $searchTerm . '%';
        $this->ensureInvoiceSchema();

        // Preferred source: the client master, which deduplicates customers
        // and holds the latest saved details for each one.
        if ($this->hasTableColumn($this->invoiceClientTable, 'client_key')) {
            try {
                $this->ensureUserInvoiceClients($userId);
                $sql = "SELECT receiver_name, receiver_address, gst_no, pan_no, supply
                        FROM `{$this->invoiceClientTable}`
                        WHERE user_id = ? AND receiver_name LIKE ? AND receiver_name <> ''
                        ORDER BY receiver_name ASC, updated_at DESC
                        LIMIT $limit";
                $stmt = mysqli_prepare($this->dbConnect, $sql);
                if ($stmt) {
                    mysqli_stmt_bind_param($stmt, 'is', $userId, $like);
                    if (mysqli_stmt_execute($stmt)
                        && mysqli_stmt_bind_result($stmt, $receiverName, $receiverAddress, $gstNo, $panNo, $supply)) {
                        $customers = [];
                        while (mysqli_stmt_fetch($stmt)) {
                            $customers[] = [
                                'receiver_name' => trim((string) $receiverName),
                                'receiver_address' => (string) $receiverAddress,
                                'gst_no' => (string) $gstNo,
                                'pan_no' => (string) $panNo,
                                'supply' => (string) $supply
                            ];
                        }
                        mysqli_stmt_close($stmt);
                        return $customers;
                    }
                    mysqli_stmt_close($stmt);
                }
            } catch (\Throwable $e) {
                error_log('PCS Invoice customer suggestion warning: ' . $e->getMessage());
            }
        }

        // Fallback for hosts where the client table could not be created.
        $clientKeyExpr = "CASE
                            WHEN TRIM(COALESCE(pan_no, '')) <> '' THEN CONCAT('PAN:', UPPER(TRIM(pan_no)))
                            WHEN TRIM(COALESCE(gst_no, '')) <> '' THEN CONCAT('GST:', UPPER(TRIM(gst_no)))
                            WHEN TRIM(COALESCE(receiver_address, '')) <> '' THEN CONCAT('ADDR:', LOWER(TRIM(receiver_address)))
                            ELSE CONCAT('ROW:', id)
                          END";

        $sql = "SELECT io.receiver_name, io.receiver_address, io.gst_no, io.pan_no, io.supply
                FROM {$this->invoiceOrderTable} io
                INNER JOIN (
                    SELECT $clientKeyExpr AS client_key, MAX(id) AS latest_id
                    FROM {$this->invoiceOrderTable}
                    WHERE user_id = ? AND receiver_name LIKE ? AND receiver_name <> ''
                    GROUP BY client_key
                ) latest ON latest.latest_id = io.id
                ORDER BY io.receiver_name ASC, io.id DESC
                LIMIT $limit";

        $stmt = mysqli_prepare($this->dbConnect, $sql);
        if (!$stmt) {
            return [];
        }

        mysqli_stmt_bind_param($stmt, "is", $userId, $like);
        if (!mysqli_stmt_execute($stmt)) {
            mysqli_stmt_close($stmt);
            return [];
        }

        if (!mysqli_stmt_bind_result($stmt, $receiverName, $receiverAddress, $gstNo, $panNo, $supply)) {
            mysqli_stmt_close($stmt);
            return [];
        }

        $customers = [];
        while (mysqli_stmt_fetch($stmt)) {
            $customers[] = [
                'receiver_name' => trim((string) $receiverName),
                'receiver_address' => (string) $receiverAddress,
                'gst_no' => (string) $gstNo,
                'pan_no' => (string) $panNo,
                'supply' => (string) $supply
            ];
        }

        mysqli_stmt_close($stmt);
        return $customers;
    }
}
?>