-- Полное учебное обновление витрины. Из OLTP только оплаченные продажи.
BEGIN;
TRUNCATE analytics.fact_sales, analytics.dim_date, analytics.dim_customer, analytics.dim_product;

INSERT INTO analytics.dim_date (date_id, calendar_year, calendar_month, calendar_quarter)
SELECT DISTINCT order_date,
       EXTRACT(YEAR FROM order_date)::smallint,
       EXTRACT(MONTH FROM order_date)::smallint,
       EXTRACT(QUARTER FROM order_date)::smallint
FROM sportshop.orders;

INSERT INTO analytics.dim_customer (customer_id, customer_name, city_name, region)
SELECT c.customer_id, c.full_name, ct.city_name, ct.region
FROM sportshop.customer AS c
INNER JOIN sportshop.city AS ct ON ct.city_id = c.city_id;

INSERT INTO analytics.dim_product (product_id, sku, product_name, category_name, brand_name)
SELECT p.product_id, p.sku, p.product_name, c.category_name, b.brand_name
FROM sportshop.product AS p
INNER JOIN sportshop.category AS c ON c.category_id = p.category_id
INNER JOIN sportshop.brand AS b ON b.brand_id = p.brand_id;

INSERT INTO analytics.fact_sales (order_id, product_id, date_id, customer_id, quantity, unit_price)
SELECT i.order_id, i.product_id, o.order_date, o.customer_id, i.quantity, i.unit_price
FROM sportshop.order_item AS i
INNER JOIN sportshop.orders AS o ON o.order_id = i.order_id
INNER JOIN sportshop.payment AS pay ON pay.order_id = o.order_id
WHERE o.order_status <> 'canceled' AND pay.payment_status = 'paid';
COMMIT;

ANALYZE analytics.fact_sales;
