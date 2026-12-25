CREATE TABLE IF NOT EXISTS amazon_sales_raw (
    index_id TEXT,
    order_id TEXT,
    order_date TEXT,
    status TEXT,
    fulfilment TEXT,
    sales_channel TEXT,
    ship_service_level TEXT,
    style TEXT,
    sku TEXT,
    category TEXT,
    size TEXT,
    asin TEXT,
    courier_status TEXT,
    qty TEXT,
    currency TEXT,
    amount TEXT,
    ship_city TEXT,
    ship_state TEXT,
    ship_postal_code TEXT,
    ship_country TEXT,
    promotion_ids TEXT,
    b2b TEXT,
    fulfilled_by TEXT
);



CREATE TABLE amazon_sales_clean AS
SELECT
    index_id, -- Row index preserve rakha hai audit ke liye
    TRIM(order_id) AS order_id, -- Leading/trailing spaces hataye

    -- Date parsing: CSV mein MM-DD-YY text format aata hai; agar kisi row mein
    -- slash (MM/DD/YY) ya invalid date ho to NULL rakho taaki poori query fail na ho
    CASE
        WHEN TRIM(order_date) ~ '^\d{2}-\d{2}-\d{2}$' THEN TO_DATE(TRIM(order_date), 'MM-DD-YY')
        WHEN TRIM(order_date) ~ '^\d{2}/\d{2}/\d{2}$' THEN TO_DATE(TRIM(order_date), 'MM/DD/YY')
        ELSE NULL
    END AS order_date,

    TRIM(status) AS status, -- Order status clean kiya (Cancelled, Shipped, etc.)
    TRIM(fulfilment) AS fulfilment, -- Amazon vs Merchant clean kiya
    TRIM(sales_channel) AS sales_channel, -- Header/value ke extra spaces hataye
    TRIM(ship_service_level) AS ship_service_level,
    TRIM(style) AS style,
    TRIM(sku) AS sku,
    COALESCE(NULLIF(INITCAP(TRIM(category)), ''), 'Unknown') AS category, -- Case uniform + blank safe
    TRIM(size) AS size,
    TRIM(asin) AS asin,

    -- Blanks/empty strings ko 'Unknown' kiya taaki charts mein blank slice na aaye
    COALESCE(NULLIF(TRIM(courier_status), ''), 'Unknown') AS courier_status,

    -- qty text se safe INT conversion (non-numeric/blank ho to 0)
    CASE
        WHEN TRIM(qty::TEXT) ~ '^-?\d+$' THEN TRIM(qty::TEXT)::INT
        ELSE 0
    END AS qty,

    -- Currency blanks ko 'INR' set kiya (Amazon.in domestic consistency)
    COALESCE(NULLIF(TRIM(currency), ''), 'INR') AS currency,

    -- amount text se safe NUMERIC conversion (comma/blank/non-numeric ho to 0)
    CASE
        WHEN REGEXP_REPLACE(TRIM(amount::TEXT), ',', '', 'g') ~ '^-?\d+(\.\d+)?$'
            THEN REGEXP_REPLACE(TRIM(amount::TEXT), ',', '', 'g')::NUMERIC(12, 2)
        ELSE 0::NUMERIC(12, 2)
    END AS amount,

    -- ship-city: blank aur '1' (noise/shifted value) dono ko 'Unknown' kiya
    CASE
        WHEN ship_city IS NULL OR TRIM(ship_city) IN ('', '1') THEN 'Unknown'
        ELSE INITCAP(TRIM(ship_city))
    END AS ship_city,

    COALESCE(NULLIF(INITCAP(TRIM(ship_state)), ''), 'Unknown') AS ship_state,
    COALESCE(NULLIF(TRIM(ship_postal_code), ''), 'Unknown') AS ship_postal_code,
    COALESCE(NULLIF(TRIM(ship_country), ''), 'IN') AS ship_country,
    COALESCE(NULLIF(TRIM(promotion_ids), ''), 'No Promo') AS promotion_ids,

    -- b2b boolean normalization (TRUE/FALSE/text safe handling)
    CASE
        WHEN LOWER(TRIM(b2b::TEXT)) IN ('true', 't', '1', 'yes') THEN TRUE
        ELSE FALSE
    END AS b2b,

    COALESCE(NULLIF(TRIM(fulfilled_by), ''), 'Unknown') AS fulfilled_by
FROM amazon_sales_raw;

-- =====================================================================
-- 2. KPI CROSS-CHECK (Google Sheets KPI_Validation se match karne ke liye)
-- =====================================================================
SELECT
    status,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(qty) AS total_qty,
    SUM(amount) AS total_amount
FROM amazon_sales_clean
GROUP BY status
ORDER BY total_amount DESC;

-- =====================================================================
-- 3. EXACT DUPLICATE CHECK (Order ID + SKU + Date + Amount)
--    Reason: Multi-item orders ko duplicate na samjhein; sirf exact repeat pakdein
-- =====================================================================
SELECT
    order_id,
    sku,
    order_date,
    amount,
    COUNT(*) AS duplicate_count
FROM amazon_sales_clean
GROUP BY order_id, sku, order_date, amount
HAVING COUNT(*) > 1;

-- =====================================================================
-- 4. QUICK NULL / ANOMALY AUDIT (order_date parse check & zero-qty check)
-- =====================================================================
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_date IS NULL) AS unparsed_dates,
    COUNT(*) FILTER (WHERE qty = 0) AS zero_qty_rows,
    COUNT(*) FILTER (WHERE amount = 0) AS zero_amount_rows,
    COUNT(*) FILTER (WHERE ship_city = 'Unknown') AS unknown_cities
FROM amazon_sales_clean;
