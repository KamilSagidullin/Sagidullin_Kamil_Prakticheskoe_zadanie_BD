-- Дополнение: готовое представление для ежемесячного отчета менеджера.
-- Число заказов/покупателей нельзя складывать по категориям: один заказ
-- или покупатель может относиться к нескольким категориям.
CREATE VIEW analytics.v_monthly_category_sales AS
SELECT date_trunc('month', f.date_id)::date AS month_start,
       p.category_name,
       COUNT(DISTINCT f.order_id) AS order_count,
       COUNT(DISTINCT f.customer_id) AS buyer_count,
       SUM(f.quantity) AS units_sold,
       SUM(f.revenue) AS revenue,
       ROUND(SUM(f.revenue) / NULLIF(SUM(f.quantity), 0), 2) AS avg_sold_unit_price
FROM analytics.fact_sales AS f
INNER JOIN analytics.dim_product AS p USING (product_id)
GROUP BY date_trunc('month', f.date_id)::date, p.category_name;
