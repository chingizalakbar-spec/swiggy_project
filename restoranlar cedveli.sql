CREATE TABLE swiggy_project.restoranlar (
    restaurant_id VARCHAR(50) PRIMARY KEY,
    restaurant_name VARCHAR(200),
    city VARCHAR(100),
    cuisines VARCHAR(150),
    food_category VARCHAR(150)
);

INSERT INTO swiggy_project.restoranlar (
    restaurant_id,
    restaurant_name,
    city,
    cuisines,
    food_category
)
SELECT DISTINCT ON (restaurant_id)
    restaurant_id,
    restaurant_name,
    city,
    cuisines,
    food_category
FROM swiggy_project.swiggy_temiz
WHERE restaurant_id IS NOT NULL
  AND restaurant_id <> ''
ORDER BY restaurant_id;

SELECT COUNT(*) FROM swiggy_project.restoranlar;
SELECT * FROM swiggy_project.restoranlar;