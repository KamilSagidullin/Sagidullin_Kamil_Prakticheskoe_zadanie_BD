DO $$
BEGIN
    IF (
        SELECT SUM(units_sold) FROM analytics.v_monthly_category_sales
    ) IS DISTINCT FROM (
        SELECT SUM(quantity) FROM analytics.fact_sales
    ) OR (
        SELECT SUM(revenue) FROM analytics.v_monthly_category_sales
    ) IS DISTINCT FROM (
        SELECT SUM(revenue) FROM analytics.fact_sales
    ) THEN
        RAISE EXCEPTION 'Итоги представления не совпадают с фактами';
    END IF;
    RAISE NOTICE 'OK: итоги аналитического представления совпадают с фактами';
END $$;
