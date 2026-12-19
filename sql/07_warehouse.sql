-- Аналитическая звезда, зерно: одна оплаченная строка заказа.
BEGIN;
CREATE SCHEMA analytics;

CREATE TABLE analytics.dim_date (
    date_id date PRIMARY KEY,
    calendar_year smallint NOT NULL,
    calendar_month smallint NOT NULL CHECK (calendar_month BETWEEN 1 AND 12),
    calendar_quarter smallint NOT NULL CHECK (calendar_quarter BETWEEN 1 AND 4)
);

CREATE TABLE analytics.dim_customer (
    customer_id integer PRIMARY KEY,
    customer_name text NOT NULL,
    city_name text NOT NULL,
    region text NOT NULL
);

CREATE TABLE analytics.dim_product (
    product_id integer PRIMARY KEY,
    sku text NOT NULL UNIQUE,
    product_name text NOT NULL,
    category_name text NOT NULL,
    brand_name text NOT NULL
);

CREATE TABLE analytics.fact_sales (
    order_id integer NOT NULL,
    product_id integer NOT NULL REFERENCES analytics.dim_product (product_id),
    date_id date NOT NULL REFERENCES analytics.dim_date (date_id),
    customer_id integer NOT NULL REFERENCES analytics.dim_customer (customer_id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10,2) NOT NULL CHECK (unit_price > 0),
    revenue numeric(14,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    PRIMARY KEY (order_id, product_id)
);

COMMIT;
