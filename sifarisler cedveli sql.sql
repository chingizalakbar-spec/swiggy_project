CREATE TABLE swiggy_project.sifarisler (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) REFERENCES swiggy_project.musteriler(customer_id),
    restaurant_id VARCHAR(50) REFERENCES swiggy_project.restoranlar(restaurant_id),
    order_date VARCHAR(50),
    order_time VARCHAR(100),
    delivery_date VARCHAR(50),
    quantity INTEGER,
    order_value NUMERIC(12, 2),
    discount NUMERIC(12, 2),
    delivery_charges NUMERIC(12, 2),
    tax NUMERIC(12, 2),
    net_revenue NUMERIC(12, 2),
    payment_method VARCHAR(100),
    order_status VARCHAR(100),
    delivery_time INTEGER,
    delivery_distance NUMERIC(10, 2),
    customer_rating NUMERIC(4, 2)
);

INSERT INTO swiggy_project.sifarisler (
    order_id,
    customer_id,
    restaurant_id,
    order_date,
    order_time,
    delivery_date,
    quantity,
    order_value,
    discount,
    delivery_charges,
    tax,
    net_revenue,
    payment_method,
    order_status,
    delivery_time,
    delivery_distance,
    customer_rating
)
SELECT DISTINCT ON (order_id)
    order_id,
    customer_id,
    restaurant_id,
    order_date,
    order_time,
    delivery_date,
    quantity,
    order_value,
    discount,
    delivery_charges,
    tax,
    net_revenue,
    payment_method,
    order_status,
    delivery_time,
    delivery_distance,
    customer_rating
FROM swiggy_project.swiggy_temiz
WHERE order_id IS NOT NULL
  AND order_id <> ''
ORDER BY order_id;

SELECT * FROM SWIGGY_PROJECT.SIFARISLER;