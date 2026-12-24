CREATE TABLE IF NOT EXISTS swiggy_project.swiggy_temiz AS
SELECT DISTINCT ON (order_id)
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    TRIM(restaurant_id) AS restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,
    TRIM(city) AS city,
    TRIM(cuisines) AS cuisines,
    TRIM(food_category) AS food_category,
    TRIM(order_date) AS order_date,
    TRIM(order_time) AS order_time,
    TRIM(delivery_date) AS delivery_date,
    quantity,
    order_value,
    discount,
    delivery_charges,
    tax,
    net_revenue,
    TRIM(payment_method) AS payment_method,
    TRIM(order_status) AS order_status,
    delivery_time,
    delivery_distance,
    customer_rating
FROM swiggy_project.raw_swiggy_orders
WHERE order_id IS NOT NULL
  AND TRIM(order_id) <> ''
ORDER BY order_id;
