CREATE OR REPLACE FUNCTION uk_tax_year(p_date DATE)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
DECLARE
    v_year INT := EXTRACT(YEAR FROM p_date)::INT;
    v_fiscal_start DATE := make_date(v_year, 4, 6);
BEGIN
    IF p_date >= v_fiscal_start THEN
        RETURN v_year::TEXT || '/' || RIGHT((v_year + 1)::TEXT, 2);
    ELSE
        RETURN (v_year - 1)::TEXT || '/' || RIGHT(v_year::TEXT, 2);
    END IF;
END;
$$;
