-- Индекс для выборки заказов по диапазону дат.
-- Условие частичного индекса совпадает с условием CTE.
CREATE INDEX orders_active_date_idx
    ON sportshop.orders (order_date, order_id)
    WHERE order_status <> 'canceled';

ANALYZE sportshop.orders;
