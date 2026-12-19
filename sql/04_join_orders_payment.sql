-- Для менеджера: заказ, покупатель, город, статус расчета.
-- LEFT JOIN сохраняет заказы без попытки оплаты.
SELECT o.order_id, o.order_date, c.full_name, ct.city_name, o.order_status,
       CASE
           WHEN pay.order_id IS NULL THEN 'no_payment'
           ELSE pay.payment_status
       END AS settlement_status,
       pay.method, pay.amount
FROM sportshop.orders AS o
INNER JOIN sportshop.customer AS c ON c.customer_id = o.customer_id
INNER JOIN sportshop.city AS ct ON ct.city_id = c.city_id
LEFT JOIN sportshop.payment AS pay ON pay.order_id = o.order_id
WHERE o.order_date >= DATE '2026-12-01'
  AND o.order_date < DATE '2026-12-02'
ORDER BY o.order_id;
