SELECT
    uk_tax_year(purchase_date)                              AS tax_year,
    COUNT(*)                                                AS total_batches,
    SUM(quantity)                                           AS total_units,
    ROUND(SUM(gross_spend_gbp), 2)                          AS gross_spend_gbp,
    ROUND(SUM(discount_cashback_gbp), 2)                    AS total_rebates_gbp,
    ROUND(SUM(net_spend_gbp), 2)                            AS net_spend_gbp,
    ROUND(SUM(net_spend_gbp) / NULLIF(SUM(quantity), 0), 2) AS avg_net_unit_cost_gbp
FROM stock_batches
GROUP BY uk_tax_year(purchase_date)
ORDER BY tax_year;

SELECT
    lc.theme,
    SUM(sb.quantity)                                              AS units_acquired,
    ROUND(SUM(sb.net_spend_gbp), 2)                               AS net_spend_gbp,
    ROUND(SUM(sb.net_spend_gbp) / NULLIF(SUM(sb.quantity), 0), 2) AS weighted_unit_cost_gbp,
    ROUND(
        100.0 * SUM(sb.discount_cashback_gbp) / NULLIF(SUM(sb.gross_spend_gbp), 0),
        1
    )                                                             AS effective_discount_pct
FROM stock_batches sb
JOIN lego_catalog lc ON lc.set_number = sb.set_number
GROUP BY lc.theme
ORDER BY net_spend_gbp DESC;
