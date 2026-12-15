BEGIN;

CREATE TABLE IF NOT EXISTS sources (
    source_id       SERIAL PRIMARY KEY,
    source_name     TEXT NOT NULL UNIQUE,
    source_type     TEXT NOT NULL CHECK (source_type IN ('Retailer', 'Marketplace', 'Distributor', 'Private')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS lego_catalog (
    set_number      TEXT PRIMARY KEY CHECK (set_number ~ '^[0-9]{4,7}(-[0-9]+)?$'),
    set_name        TEXT NOT NULL,
    theme           TEXT NOT NULL,
    rrp_gbp         NUMERIC(10, 2) CHECK (rrp_gbp >= 0)
);

CREATE TABLE IF NOT EXISTS stock_batches (
    batch_id                SERIAL PRIMARY KEY,
    external_batch_ref      TEXT NOT NULL UNIQUE,
    set_number              TEXT NOT NULL REFERENCES lego_catalog(set_number),
    source_id               INT NOT NULL REFERENCES sources(source_id),
    purchase_date           DATE NOT NULL,
    quantity                INT NOT NULL CHECK (quantity > 0),
    gross_spend_gbp         NUMERIC(10, 2) NOT NULL CHECK (gross_spend_gbp >= 0),
    discount_cashback_gbp   NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (discount_cashback_gbp >= 0),
    net_spend_gbp           NUMERIC(10, 2) GENERATED ALWAYS AS (gross_spend_gbp - discount_cashback_gbp) STORED,
    condition_status        TEXT NOT NULL CHECK (condition_status IN ('NISB', 'Open-Complete', 'Damaged-Box', 'Used')),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_discount_not_exceeding_gross CHECK (discount_cashback_gbp <= gross_spend_gbp)
);

CREATE TABLE IF NOT EXISTS stage_purchases_csv (
    raw_batch_ref           TEXT,
    raw_set_number          TEXT,
    raw_set_name            TEXT,
    raw_theme               TEXT,
    raw_rrp_gbp             TEXT,
    raw_source_name         TEXT,
    raw_source_type         TEXT,
    raw_purchase_date       TEXT,
    raw_quantity            TEXT,
    raw_gross_spend_gbp     TEXT,
    raw_discount_gbp        TEXT,
    raw_condition           TEXT
);

COMMIT;
