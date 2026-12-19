-- Проверка инвариантов на исходном демонстрационном наборе данных.
DO $$
DECLARE
    source_rows bigint;
    fact_rows bigint;
    source_revenue numeric;
    fact_revenue numeric;
BEGIN
    IF (SELECT count(*) FROM sportshop.orders) <> 60000 THEN
        RAISE EXCEPTION 'Количество заказов неверно';
    END IF;
    IF (SELECT count(*) FROM sportshop.order_item) <> 120000 THEN
        RAISE EXCEPTION 'Количество строк заказа неверно';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM sportshop.payment AS pay
        INNER JOIN sportshop.order_item AS i USING (order_id)
        GROUP BY pay.order_id, pay.amount
        HAVING SUM(i.quantity * i.unit_price) <> pay.amount
    ) THEN
        RAISE EXCEPTION 'Сумма расчета не равна сумме заказа';
    END IF;

    SELECT COUNT(*), SUM(i.quantity * i.unit_price)
    INTO source_rows, source_revenue
    FROM sportshop.order_item AS i
    INNER JOIN sportshop.orders AS o USING (order_id)
    INNER JOIN sportshop.payment AS pay USING (order_id)
    WHERE pay.payment_status = 'paid' AND o.order_status <> 'canceled';

    SELECT COUNT(*), SUM(revenue)
    INTO fact_rows, fact_revenue
    FROM analytics.fact_sales;

    IF source_rows IS DISTINCT FROM fact_rows
       OR source_revenue IS DISTINCT FROM fact_revenue THEN
        RAISE EXCEPTION 'Расхождение OLTP и витрины';
    END IF;

    IF EXISTS (
        SELECT o.order_id, i.product_id, o.order_date, o.customer_id, i.quantity, i.unit_price
        FROM sportshop.order_item AS i
        INNER JOIN sportshop.orders AS o USING (order_id)
        INNER JOIN sportshop.payment AS pay USING (order_id)
        WHERE pay.payment_status = 'paid' AND o.order_status <> 'canceled'
        EXCEPT
        SELECT order_id, product_id, date_id, customer_id, quantity, unit_price
        FROM analytics.fact_sales
    ) THEN
        RAISE EXCEPTION 'Неверное соответствие записей при загрузке витрины';
    END IF;

    -- Каждая ошибочная операция должна быть отклонена ограничением.
    BEGIN
        UPDATE sportshop.product SET current_price = -1 WHERE product_id = 1;
        RAISE EXCEPTION 'CHECK не сработал';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE sportshop.customer SET city_id = 99999 WHERE customer_id = 1;
        RAISE EXCEPTION 'FOREIGN KEY не сработал';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        UPDATE sportshop.product
        SET sku = (SELECT sku FROM sportshop.product WHERE product_id = 2)
        WHERE product_id = 1;
        RAISE EXCEPTION 'UNIQUE не сработал';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    BEGIN
        UPDATE sportshop.category SET category_name = NULL WHERE category_id = 1;
        RAISE EXCEPTION 'NOT NULL не сработал';
    EXCEPTION WHEN not_null_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO sportshop.order_item (order_id, product_id, quantity, unit_price)
        SELECT order_id, product_id, quantity, unit_price
        FROM sportshop.order_item LIMIT 1;
        RAISE EXCEPTION 'PRIMARY KEY не сработал';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    RAISE NOTICE 'OK: объемы, суммы, ETL, PK, FK, CHECK, UNIQUE, NOT NULL; строк продаж: %, выручка: %', fact_rows, fact_revenue;
END $$;
