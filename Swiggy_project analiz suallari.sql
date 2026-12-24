-- Sual 1: Ən çox gəlir (dövriyyə) gətirən ilk 10 restoran hansılardır?
SELECT 
    r.restaurant_id,
    r.restaurant_name,
    r.city,
    COUNT(s.order_id) AS total_orders,
    SUM(s.net_revenue) AS total_net_revenue,
    SUM(s.order_value) AS total_order_value
FROM swiggy_project.sifarisler s
INNER JOIN swiggy_project.restoranlar r 
    ON s.restaurant_id = r.restaurant_id
GROUP BY 
    r.restaurant_id, 
    r.restaurant_name, 
    r.city
ORDER BY 
    total_net_revenue DESC
LIMIT 10;

-- Sual 2: Ən populyar mətbəx növləri (cuisines) hansılardır?
SELECT 
    r.cuisines,
    COUNT(s.order_id) AS total_orders,
    SUM(s.net_revenue) AS total_net_revenue,
    ROUND(AVG(s.net_revenue), 2) AS avg_net_revenue
FROM swiggy_project.sifarisler s
INNER JOIN swiggy_project.restoranlar r 
    ON s.restaurant_id = r.restaurant_id
GROUP BY 
    r.cuisines
ORDER BY 
    total_orders DESC,
    total_net_revenue DESC;
	
	-- Sual 3: Şəhərlər üzrə sifariş sayı və gəlir (INR) paylanması
SELECT
    r.city,
    COUNT(s.order_id) AS total_orders,
    SUM(s.net_revenue) AS total_net_revenue,
    ROUND(AVG(s.net_revenue), 2) AS avg_net_revenue
FROM swiggy_project.restoranlar r
INNER JOIN swiggy_project.sifarisler s
    ON r.restaurant_id = s.restaurant_id
GROUP BY
    r.city
ORDER BY
    total_net_revenue DESC;

	-- Sual 4: Aylar üzrə sifariş sayı və xalis gəlir (INR) trendi
SELECT
    LEFT(order_date, 7) AS order_month,
    COUNT(order_id) AS total_orders,
    SUM(net_revenue) AS total_net_revenue,
    ROUND(AVG(net_revenue), 2) AS avg_net_revenue
FROM swiggy_project.sifarisler
GROUP BY
    LEFT(order_date, 7)
ORDER BY
    order_month ASC;


 -- Sual 5: Ödəniş üsulları üzrə sifariş sayı, xalis gəlir (₹ / INR) və ləğv faizi
SELECT
    s.payment_method,
    COUNT(s.order_id) AS total_orders,
    SUM(s.net_revenue) AS total_net_revenue,
    COUNT(*) FILTER (WHERE s.order_status = 'Cancelled') AS cancelled_orders,
    COUNT(*) FILTER (WHERE s.order_status = 'Delivered') AS delivered_orders,
    COUNT(*) FILTER (WHERE s.order_status = 'Delayed') AS status_delayed_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE s.order_status = 'Cancelled') / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM swiggy_project.sifarisler s
GROUP BY
    s.payment_method
ORDER BY
    total_orders DESC;

	-- Sual 6A: 45 dəqiqəlik gecikmə həddi ilə order_status uyğunluğu
SELECT
    CASE
        WHEN s.delivery_time > 45 THEN 'Delayed (>45m)'
        ELSE 'On Time (<=45m)'
    END AS delivery_sla_bucket,
    s.order_status,
    COUNT(*) AS total_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_all_orders,
    ROUND(AVG(s.delivery_time), 2) AS avg_delivery_time,
    ROUND(AVG(s.delivery_distance), 2) AS avg_distance
FROM swiggy_project.sifarisler s
GROUP BY
    1,
    s.order_status
ORDER BY
    delivery_sla_bucket,
    total_orders DESC;

	-- Sual 6B (1-ci hissə): Məsafə intervalları üzrə gecikmə (>45 dəq) analizi
SELECT
    CASE
        WHEN s.delivery_distance < 3 THEN '0 - 3 km'
        WHEN s.delivery_distance < 6 THEN '3 - 6 km'
        WHEN s.delivery_distance < 10 THEN '6 - 10 km'
        ELSE '10+ km'
    END AS distance_bucket,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE s.delivery_time > 45) AS delayed_over_45m,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE s.delivery_time > 45) / NULLIF(COUNT(*), 0),
        2
    ) AS delay_rate_pct,
    ROUND(AVG(s.delivery_time), 2) AS avg_delivery_time,
    ROUND(AVG(s.delivery_distance), 2) AS avg_distance
FROM swiggy_project.sifarisler s
WHERE s.order_status <> 'Cancelled'
GROUP BY
    1
ORDER BY
    avg_distance;

	-- Sual 6B (2-ci hissə): Günün saatı üzrə gecikmə (>45 dəq) analizi
SELECT
    LPAD(
        COALESCE(
            NULLIF(SPLIT_PART(TRIM(s.order_time), ':', 1), ''),
            '00'
        ),
        2,
        '0'
    ) AS order_hour,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE s.delivery_time > 45) AS delayed_over_45m,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE s.delivery_time > 45) / NULLIF(COUNT(*), 0),
        2
    ) AS delay_rate_pct,
    ROUND(AVG(s.delivery_time), 2) AS avg_delivery_time
FROM swiggy_project.sifarisler s
WHERE s.order_status <> 'Cancelled'
GROUP BY
    1
ORDER BY
    order_hour;

	-- Sual 6B (3-cü addım): Həftənin gününə görə gecikmə (>45 dəq) dəyişirmi?
SELECT
    TO_CHAR(TO_DATE(TRIM(order_date), 'YYYY-MM-DD'), 'Dy') AS gun,
    COUNT(*) AS cemi,
    COUNT(*) FILTER (WHERE delivery_time > 45) AS geciken,
    ROUND(100.0 * COUNT(*) FILTER (WHERE delivery_time > 45) / COUNT(*), 2) AS faiz
FROM swiggy_project.sifarisler
WHERE order_status <> 'Cancelled'
GROUP BY 1
ORDER BY 1;

-- Sual 6B (4-cü addım): Hansı şəhərdə gecikmə (>45 dəq) daha çoxdur?
SELECT
    r.city,
    COUNT(*) AS cemi,
    SUM(CASE WHEN s.delivery_time > 45 THEN 1 ELSE 0 END) AS geciken,
    ROUND(
        100.0 * SUM(CASE WHEN s.delivery_time > 45 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS faiz
FROM swiggy_project.sifarisler s
JOIN swiggy_project.restoranlar r
    ON s.restaurant_id = r.restaurant_id
WHERE s.order_status <> 'Cancelled'
GROUP BY r.city
ORDER BY faiz DESC;

-- 6B (5-ci addim): Mətbəxə görə gecikmə
SELECT
    r.cuisines,
    COUNT(*) AS cemi,
    SUM(CASE WHEN s.delivery_time > 45 THEN 1 ELSE 0 END) AS geciken,
    ROUND(
        100.0 * SUM(CASE WHEN s.delivery_time > 45 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS faiz
FROM swiggy_project.sifarisler s
JOIN swiggy_project.restoranlar r
    ON s.restaurant_id = r.restaurant_id
WHERE s.order_status <> 'Cancelled'
GROUP BY r.cuisines
ORDER BY faiz DESC;

-- 6B (6): Məhsul sayına görə gecikmə
SELECT
    quantity,
    COUNT(*) AS cemi,
    SUM(CASE WHEN delivery_time > 45 THEN 1 ELSE 0 END) AS geciken,
    ROUND(
        100.0 * SUM(CASE WHEN delivery_time > 45 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS faiz
FROM swiggy_project.sifarisler
WHERE order_status <> 'Cancelled'
GROUP BY quantity
ORDER BY quantity;

-- 10. Hər şəhərdə sifariş sayına görə TOP-3 restoran və orta reytinqi
WITH restoran_stat AS (
    SELECT
        r.city,
        r.restaurant_id,
        r.cuisines,
        COUNT(*) AS cemi_sifaris,
        ROUND(AVG(s.customer_rating)::numeric, 2) AS orta_reytinq
    FROM swiggy_project.sifarisler s
    JOIN swiggy_project.restoranlar r
        ON s.restaurant_id = r.restaurant_id
    WHERE s.order_status <> 'Cancelled'
    GROUP BY r.city, r.restaurant_id, r.cuisines
),
siralanmis AS (
    SELECT
        city,
        restaurant_id,
        cuisines,
        cemi_sifaris,
        orta_reytinq,
        DENSE_RANK() OVER (
            PARTITION BY city
            ORDER BY cemi_sifaris DESC
        ) AS seher_ici_sira
    FROM restoran_stat
)
SELECT *
FROM siralanmis
WHERE seher_ici_sira <= 3
ORDER BY city, seher_ici_sira;