EXPLAIN (ANALYZE, BUFFERS)
-- CTE: 5 товаров с максимальной выручкой по оплаченным заказам
-- за неделю [01.12.2026; 08.12.2026). Рубли; отмененные заказы исключаем.
WITH paid_week AS (
    SELECT o.order_id
    FROM sportshop.orders AS o
    INNER JOIN sportshop.payment AS pay ON pay.order_id = o.order_id
    WHERE o.order_date >= DATE '2026-12-01'
      AND o.order_date < DATE '2026-12-08'
      AND o.order_status <> 'canceled'
      AND pay.payment_status = 'paid'
),
product_sales AS (
    SELECT i.product_id,
           SUM(i.quantity) AS units_sold,
           SUM(i.quantity * i.unit_price) AS revenue
    FROM paid_week AS pw
    INNER JOIN sportshop.order_item AS i ON i.order_id = pw.order_id
    GROUP BY i.product_id
)
SELECT p.sku, p.product_name, b.brand_name, ps.units_sold, ps.revenue
FROM product_sales AS ps
INNER JOIN sportshop.product AS p ON p.product_id = ps.product_id
INNER JOIN sportshop.brand AS b ON b.brand_id = p.brand_id
ORDER BY ps.revenue DESC, p.sku
LIMIT 5;
