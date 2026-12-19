-- Быстрый отчет из звезды: выручка и количество проданных единиц
-- по региону, кварталу и категории. Категория входит в измерение товара.
SELECT d.calendar_year, d.calendar_quarter,
       c.region, p.category_name,
       SUM(f.quantity) AS units_sold,
       SUM(f.revenue) AS revenue
FROM analytics.fact_sales AS f
INNER JOIN analytics.dim_date AS d ON d.date_id = f.date_id
INNER JOIN analytics.dim_customer AS c ON c.customer_id = f.customer_id
INNER JOIN analytics.dim_product AS p ON p.product_id = f.product_id
WHERE d.calendar_year = 2026
GROUP BY d.calendar_year, d.calendar_quarter, c.region, p.category_name
ORDER BY d.calendar_year, d.calendar_quarter, c.region, p.category_name;
