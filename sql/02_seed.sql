-- Воспроизводимые синтетические данные; запускать один раз после 01_schema.sql.
BEGIN;
SET search_path = sportshop, public;

INSERT INTO city (city_name, region) VALUES
    ('Пермь', 'Пермский край'), ('Кунгур', 'Пермский край'),
    ('Екатеринбург', 'Свердловская область'), ('Ижевск', 'Удмуртия'),
    ('Казань', 'Татарстан'), ('Уфа', 'Башкортостан');

INSERT INTO category (category_name) VALUES
    ('Силовой инвентарь'), ('Бокс'), ('Фитнес-аксессуары'),
    ('Йога'), ('Спортивная одежда'), ('Кардиотренировки');

INSERT INTO brand (brand_name) VALUES
    ('Ural Motion'), ('Volga Fit'), ('North Power'), ('Tempo Lab'), ('Peak Sport');

INSERT INTO customer (full_name, email, city_id)
SELECT 'Учебный покупатель ' || i, 'customer' || i || '@example.test',
       1 + (i % 6)
FROM generate_series(1, 1500) AS g(i)
ORDER BY i;

-- 6 категорий × 5 брендов × 4 варианта = 120 товаров.
WITH variants (category_id, variant_no, item_name, base_price) AS (
    VALUES
        (1,1,'Гантели 5 кг',3800), (1,2,'Гиря 12 кг',4400),
        (1,3,'Гриф 120 см',3100), (1,4,'Диски 2,5 кг',2500),
        (2,1,'Перчатки 12 oz',3300), (2,2,'Бинты',650),
        (2,3,'Лапы тренировочные',2100), (2,4,'Скакалка',560),
        (3,1,'Эспандер',870), (3,2,'Массажный ролик',1400),
        (3,3,'Резиновая петля',730), (3,4,'Шейкер',520),
        (4,1,'Коврик для йоги',1600), (4,2,'Блок для йоги',750),
        (4,3,'Ремень для растяжки',480), (4,4,'Подушка для медитации',1700),
        (5,1,'Футболка',1500), (5,2,'Шорты',1700),
        (5,3,'Компрессионная майка',2200), (5,4,'Толстовка',3100),
        (6,1,'Степ-платформа',4600), (6,2,'Пульсометр',5200),
        (6,3,'Утяжелители',1600), (6,4,'Мини-степпер',8900)
)
INSERT INTO product (sku, product_name, category_id, brand_id, current_price, stock_quantity)
SELECT 'S-' || v.category_id || '-' || b.brand_id || '-' || v.variant_no,
       v.item_name, v.category_id, b.brand_id,
       v.base_price + b.brand_id * 85, 15 + v.variant_no * 10 + b.brand_id
FROM variants AS v
CROSS JOIN brand AS b
ORDER BY v.category_id, b.brand_id, v.variant_no;

-- 60000 заказов за два календарных года (по 30 тыс. на год приблизительно).
INSERT INTO orders (customer_id, order_date, order_status)
SELECT 1 + ((i * 41) % 1500),
       DATE '2025-01-01' + ((i * 17) % 730),
       CASE
           WHEN i % 11 = 0 THEN 'canceled'
           WHEN i % 10 = 0 OR i % 7 = 0 OR i % 13 = 0 THEN 'new'
           WHEN i % 4 = 0 THEN 'confirmed'
           ELSE 'shipped'
       END
FROM generate_series(1, 60000) AS g(i)
ORDER BY i;

-- В каждом заказе 1–3 разных позиции. Цена заказа отличается от каталожной.
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT o.order_id, p.product_id,
       1 + (o.order_id + n.line_no) % 4,
       round(p.current_price * (90 + (o.order_id % 11)) / 100, 2)
FROM orders AS o
CROSS JOIN LATERAL generate_series(1, 1 + o.order_id % 3) AS n(line_no)
INNER JOIN product AS p
    ON p.product_id = 1 + ((o.order_id * 19 + n.line_no * 23) % 120);

INSERT INTO payment (order_id, method, payment_status, amount, paid_at)
SELECT o.order_id,
       CASE WHEN o.order_id % 2 = 0 THEN 'card' ELSE 'sbp' END,
       CASE
           WHEN o.order_id % 7 = 0 THEN 'pending'
           WHEN o.order_id % 13 = 0 THEN 'failed'
           ELSE 'paid'
       END,
       SUM(i.quantity * i.unit_price),
       CASE
           WHEN o.order_id % 7 <> 0 AND o.order_id % 13 <> 0
           THEN o.order_date + INTERVAL '12 hours'
       END
FROM orders AS o
INNER JOIN order_item AS i USING (order_id)
WHERE o.order_status <> 'canceled'
  AND o.order_id % 10 <> 0
GROUP BY o.order_id, o.order_date;
COMMIT;

ANALYZE sportshop.city;
ANALYZE sportshop.customer;
ANALYZE sportshop.category;
ANALYZE sportshop.brand;
ANALYZE sportshop.product;
ANALYZE sportshop.orders;
ANALYZE sportshop.order_item;
ANALYZE sportshop.payment;
