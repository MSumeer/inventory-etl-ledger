BEGIN;

INSERT INTO lego_catalog (set_number, set_name, theme, rrp_gbp)
SELECT DISTINCT
    TRIM(raw_set_number),
    TRIM(raw_set_name),
    COALESCE(NULLIF(TRIM(raw_theme), ''), 'Uncategorized'),
    NULLIF(TRIM(raw_rrp_gbp), '')::NUMERIC(10, 2)
FROM stage_purchases_csv
WHERE TRIM(raw_set_number) ~ '^[0-9]{4,7}(-[0-9]+)?$'
ON CONFLICT (set_number) DO UPDATE
SET set_name = EXCLUDED.set_name,
    theme    = EXCLUDED.theme,
    rrp_gbp  = COALESCE(EXCLUDED.rrp_gbp, lego_catalog.rrp_gbp);

INSERT INTO sources (source_name, source_type)
SELECT DISTINCT
    INITCAP(TRIM(raw_source_name)),
    CASE LOWER(TRIM(raw_source_type))
        WHEN 'retailer'    THEN 'Retailer'
        WHEN 'marketplace' THEN 'Marketplace'
        WHEN 'distributor' THEN 'Distributor'
        ELSE 'Private'
    END
FROM stage_purchases_csv
WHERE NULLIF(TRIM(raw_source_name), '') IS NOT NULL
ON CONFLICT (source_name) DO NOTHING;

WITH cleaned AS (
    SELECT
        TRIM(raw_batch_ref) AS external_batch_ref,
        TRIM(raw_set_number) AS set_number,
        INITCAP(TRIM(raw_source_name)) AS source_name,
        CASE
            WHEN TRIM(raw_purchase_date) ~ '^\d{4}-\d{2}-\d{2}$'
                THEN TO_DATE(TRIM(raw_purchase_date), 'YYYY-MM-DD')
            WHEN TRIM(raw_purchase_date) ~ '^\d{2}/\d{2}/\d{4}$'
                THEN TO_DATE(TRIM(raw_purchase_date), 'DD/MM/YYYY')
            ELSE NULL
        END AS purchase_date,
        TRIM(raw_quantity)::INT AS quantity,
        ABS(TRIM(raw_gross_spend_gbp)::NUMERIC(10, 2)) AS gross_spend_gbp,
        ABS(COALESCE(NULLIF(TRIM(raw_discount_gbp), ''), '0')::NUMERIC(10, 2)) AS discount_cashback_gbp,
        CASE UPPER(TRIM(raw_condition))
            WHEN 'NISB'          THEN 'NISB'
            WHEN 'NEW'           THEN 'NISB'
            WHEN 'OPEN-COMPLETE' THEN 'Open-Complete'
            WHEN 'DAMAGED-BOX'   THEN 'Damaged-Box'
            ELSE 'Used'
        END AS condition_status
    FROM stage_purchases_csv
)
INSERT INTO stock_batches (
    external_batch_ref,
    set_number,
    source_id,
    purchase_date,
    quantity,
    gross_spend_gbp,
    discount_cashback_gbp,
    condition_status
)
SELECT
    c.external_batch_ref,
    c.set_number,
    s.source_id,
    c.purchase_date,
    c.quantity,
    c.gross_spend_gbp,
    c.discount_cashback_gbp,
    c.condition_status
FROM cleaned c
JOIN sources s ON s.source_name = c.source_name
WHERE c.purchase_date IS NOT NULL
ON CONFLICT (external_batch_ref) DO UPDATE
SET quantity              = EXCLUDED.quantity,
    gross_spend_gbp       = EXCLUDED.gross_spend_gbp,
    discount_cashback_gbp = EXCLUDED.discount_cashback_gbp,
    condition_status      = EXCLUDED.condition_status,
    updated_at            = NOW();

TRUNCATE TABLE stage_purchases_csv;

COMMIT;
