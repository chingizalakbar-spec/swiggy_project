CREATE TABLE swiggy_project.musteriler (
    customer_id VARCHAR(50) PRIMARY KEY
);

INSERT INTO swiggy_project.musteriler (customer_id)
SELECT DISTINCT customer_id
FROM swiggy_project.swiggy_temiz
WHERE customer_id IS NOT NULL
  AND customer_id <> '';

SELECT COUNT(*) FROM swiggy_project.musteriler;
