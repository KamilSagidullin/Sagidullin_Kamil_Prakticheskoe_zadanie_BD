-- Для аналитика: рейтинг категорий внутри каждого месяца,
-- накопительная выручка и разница с предыдущим месяцем.
WITH monthly_sales AS (
    SELECT date_trunc('month', o.order_date)::date AS month_start,
           c.category_id, c.category_name,
           SUM(i.quantity * i.unit_price) AS revenue
    FROM sportshop.orders AS o
    INNER JOIN sportshop.payment AS pay ON pay.order_id = o.order_id
    INNER JOIN sportshop.order_item AS i ON i.order_id = o.order_id
    INNER JOIN sportshop.product AS p ON p.product_id = i.product_id
    INNER JOIN sportshop.category AS c ON c.category_id = p.category_id
    WHERE o.order_date >= DATE '2026-01-01'
      AND o.order_date < DATE '2027-01-01'
      AND o.order_status <> 'canceled'
      AND pay.payment_status = 'paid'
    GROUP BY date_trunc('month', o.order_date)::date, c.category_id, c.category_name
)
SELECT month_start, category_name, revenue,
       RANK() OVER (PARTITION BY month_start ORDER BY revenue DESC) AS month_rank,
       SUM(revenue) OVER (
           PARTITION BY category_id ORDER BY month_start
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_revenue,
       revenue - LAG(revenue) OVER (
           PARTITION BY category_id ORDER BY month_start
       ) AS change_from_previous_month
FROM monthly_sales
ORDER BY month_start, month_rank, category_name;
