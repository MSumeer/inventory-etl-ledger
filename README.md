# inventory-etl-ledger
PostgreSQL Database Toy inventory tracker with idempotent CSV-to-production ETL, UK tax-year logic (6 Apr – 5 Apr), and multi-year P&amp;L analytics.
# UK Sole-Trader Inventory & Financial Ledger (PostgreSQL 18)

An audit-ready relational database and idempotent ETL pipeline built in **PostgreSQL 18** and **PL/pgSQL** to replace manual spreadsheets for a UK sole-trader toy reselling business.

## Problem Statement
Tracking multi-supplier inventory purchases, promotional rebates, cashback, condition grading, and UK HMRC fiscal boundaries (`6 April – 5 April`) in spreadsheets introduces silent formula drift, duplicate rows on re-imports, and manual tax-year rollups. This repository implements a normalized relational source of truth with strict database-level constraints, deterministic fiscal functions, and repeatable CSV ingestion.

## Architecture & Data Flow

```mermaid
flowchart LR
    A[Raw Supplier CSV] -->|COPY / Staging| B[(stage_purchases_csv)]
    B -->|Regex Date Parse & CASE Normalization| C{Validation & Catalog Join}
    C -->|JOIN lego_catalog & sources| D[(stock_batches)]
    D -->|ON CONFLICT Idempotency| D
    D -->|uk_tax_year DATE| E[HMRC P&L & Unit Cost Views]
