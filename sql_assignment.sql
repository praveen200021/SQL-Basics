
-- Section 1: SQL Basics

-- Q1: Create employees table
CREATE TABLE employees (
    emp_id INT PRIMARY KEY NOT NULL,
    emp_name TEXT NOT NULL,
    age INT CHECK (age >= 18),
    email TEXT UNIQUE,
    salary DECIMAL DEFAULT 30000
);

-- Q6: Modify products table
ALTER TABLE products
ADD CONSTRAINT pk_product PRIMARY KEY (product_id);

ALTER TABLE products
ALTER COLUMN price SET DEFAULT 50.00;

-- Q7: INNER JOIN for students and classes
SELECT s.student_name, c.class_name
FROM students s
INNER JOIN classes c ON s.class_id = c.class_id;

-- Q8: LEFT JOIN to show all products with or without orders
SELECT o.order_id, c.customer_name, p.product_name
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id
LEFT JOIN customers c ON o.customer_id = c.customer_id;

-- Q9: Total sales amount per product
SELECT p.product_name, SUM(oi.quantity * oi.price) AS total_sales
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name;

-- Q10: Order ID, Customer Name, Quantity
SELECT o.order_id, c.customer_name, oi.quantity
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id;

-- Section 2: Maven Movies SQL Queries

SELECT * FROM actor;
SELECT * FROM customer;
SELECT DISTINCT country FROM country;
SELECT * FROM customer WHERE active = 1;
SELECT rental_id FROM rental WHERE customer_id = 1;
SELECT * FROM film WHERE rental_duration > 5;
SELECT COUNT(*) FROM film WHERE replacement_cost > 15 AND replacement_cost < 20;
SELECT COUNT(DISTINCT first_name) FROM actor;
SELECT * FROM customer LIMIT 10;
SELECT * FROM customer WHERE first_name LIKE 'b%' LIMIT 3;
SELECT title FROM film WHERE rating = 'G' LIMIT 5;
SELECT * FROM customer WHERE first_name LIKE 'a%';
SELECT * FROM customer WHERE first_name LIKE '%a';
SELECT city FROM city WHERE city LIKE 'a%a' LIMIT 4;
SELECT * FROM customer WHERE first_name ILIKE '%ni%';
SELECT * FROM customer WHERE first_name LIKE '_r%';
SELECT * FROM customer WHERE first_name LIKE 'a%' AND LENGTH(first_name) >= 5;
SELECT * FROM customer WHERE first_name LIKE 'a%o';
SELECT * FROM film WHERE rating IN ('PG', 'PG-13');
SELECT * FROM film WHERE length BETWEEN 50 AND 100;
SELECT * FROM actor LIMIT 50;
SELECT DISTINCT film_id FROM inventory;

-- Section 3: Functions

SELECT COUNT(*) AS total_rentals FROM rental;
SELECT AVG(rental_duration) FROM film;
SELECT UPPER(first_name), UPPER(last_name) FROM customer;
SELECT rental_id, EXTRACT(MONTH FROM rental_date) AS rental_month FROM rental;
SELECT customer_id, COUNT(*) AS rental_count FROM rental GROUP BY customer_id;
SELECT store_id, SUM(amount) AS revenue FROM payment GROUP BY store_id;
SELECT c.name AS category, COUNT(*) AS rental_count
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name;
SELECT l.name AS language, AVG(f.rental_rate) AS avg_rate
FROM film f
JOIN language l ON f.language_id = l.language_id
GROUP BY l.name;

-- Joins

SELECT f.title, c.first_name, c.last_name
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN customer c ON r.customer_id = c.customer_id;

SELECT a.first_name, a.last_name
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film f ON fa.film_id = f.film_id
WHERE f.title = 'Gone with the Wind';

SELECT c.first_name, c.last_name, SUM(p.amount) AS total_spent
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id;

SELECT c.first_name, c.last_name, f.title
FROM customer c
JOIN address a ON c.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
JOIN rental r ON c.customer_id = r.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
WHERE ci.city = 'London';


-- Section 4: Window Functions

-- 1. Rank customers by total spending
SELECT 
  customer_id,
  first_name,
  last_name,
  SUM(amount) AS total_spent,
  RANK() OVER (ORDER BY SUM(amount) DESC) AS spending_rank
FROM customer
JOIN payment ON customer.customer_id = payment.customer_id
GROUP BY customer_id, first_name, last_name;

-- 2. Cumulative revenue by film over time
SELECT 
  f.title,
  p.payment_date,
  SUM(p.amount) OVER (PARTITION BY f.film_id ORDER BY p.payment_date) AS cumulative_revenue
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id;

-- 3. Average rental duration by film length
SELECT 
  film_id,
  length,
  rental_duration,
  AVG(rental_duration) OVER (PARTITION BY length) AS avg_duration_for_length
FROM film;

-- 4. Top 3 films in each category by rental count
WITH film_rentals AS (
  SELECT 
    c.name AS category,
    f.title,
    COUNT(r.rental_id) AS rental_count
  FROM rental r
  JOIN inventory i ON r.inventory_id = i.inventory_id
  JOIN film f ON i.film_id = f.film_id
  JOIN film_category fc ON f.film_id = fc.film_id
  JOIN category c ON fc.category_id = c.category_id
  GROUP BY c.name, f.title
)
SELECT *
FROM (
  SELECT *,
         RANK() OVER (PARTITION BY category ORDER BY rental_count DESC) AS rank
  FROM film_rentals
) ranked
WHERE rank <= 3;

-- 5. Difference in rentals vs average
WITH rental_counts AS (
  SELECT customer_id, COUNT(*) AS total_rentals
  FROM rental
  GROUP BY customer_id
),
avg_rentals AS (
  SELECT AVG(total_rentals) AS avg_rental FROM rental_counts
)
SELECT 
  r.customer_id,
  r.total_rentals,
  a.avg_rental,
  r.total_rentals - a.avg_rental AS diff_from_avg
FROM rental_counts r, avg_rentals a;

-- 6. Monthly revenue trend
SELECT 
  DATE_TRUNC('month', payment_date) AS month,
  SUM(amount) AS monthly_revenue
FROM payment
GROUP BY month
ORDER BY month;

-- 7. Customers in top 20% spending
WITH customer_spending AS (
  SELECT customer_id, SUM(amount) AS total_spent
  FROM payment
  GROUP BY customer_id
),
ranked_customers AS (
  SELECT *,
         NTILE(5) OVER (ORDER BY total_spent DESC) AS spending_percentile
  FROM customer_spending
)
SELECT * 
FROM ranked_customers
WHERE spending_percentile = 1;

-- 8. Running total of rentals per category
WITH category_rentals AS (
  SELECT 
    c.name AS category,
    COUNT(r.rental_id) AS rental_count
  FROM rental r
  JOIN inventory i ON r.inventory_id = i.inventory_id
  JOIN film f ON i.film_id = f.film_id
  JOIN film_category fc ON f.film_id = fc.film_id
  JOIN category c ON fc.category_id = c.category_id
  GROUP BY c.name
)
SELECT 
  category,
  rental_count,
  SUM(rental_count) OVER (ORDER BY rental_count DESC) AS running_total
FROM category_rentals;

-- 9. Films rented less than average in their category
WITH category_avg AS (
  SELECT 
    fc.category_id,
    AVG(rental_count) AS avg_rentals
  FROM (
    SELECT f.film_id, fc.category_id, COUNT(r.rental_id) AS rental_count
    FROM film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN film_category fc ON f.film_id = fc.film_id
    GROUP BY f.film_id, fc.category_id
  ) AS film_rentals
  GROUP BY fc.category_id
)
SELECT f.title, c.name AS category
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY f.title, c.name, fc.category_id
HAVING COUNT(r.rental_id) < (
  SELECT avg_rentals FROM category_avg WHERE category_avg.category_id = fc.category_id
);

-- 10. Top 5 revenue months
SELECT 
  TO_CHAR(payment_date, 'YYYY-MM') AS month,
  SUM(amount) AS total_revenue
FROM payment
GROUP BY month
ORDER BY total_revenue DESC
LIMIT 5;

-- Section 5: CTEs and Normalization

-- CTE 1: Actor names and number of films
WITH actor_films AS (
  SELECT actor_id, COUNT(film_id) AS film_count
  FROM film_actor
  GROUP BY actor_id
)
SELECT a.first_name, a.last_name, af.film_count
FROM actor a
JOIN actor_films af ON a.actor_id = af.actor_id;

-- CTE 2: Film and language
WITH film_lang AS (
  SELECT film_id, title, language_id, rental_rate FROM film
)
SELECT fl.title, l.name AS language, fl.rental_rate
FROM film_lang fl
JOIN language l ON fl.language_id = l.language_id;

-- CTE 3: Total revenue per customer
WITH customer_revenue AS (
  SELECT customer_id, SUM(amount) AS total_spent
  FROM payment
  GROUP BY customer_id
)
SELECT * FROM customer_revenue;

-- CTE 4: Rank films by rental duration
WITH ranked_films AS (
  SELECT title, rental_duration,
         RANK() OVER (ORDER BY rental_duration DESC) AS duration_rank
  FROM film
)
SELECT * FROM ranked_films;

-- CTE 5: Customers with >2 rentals
WITH frequent_customers AS (
  SELECT customer_id, COUNT(*) AS rental_count
  FROM rental
  GROUP BY customer_id
  HAVING COUNT(*) > 2
)
SELECT c.*
FROM customer c
JOIN frequent_customers fc ON c.customer_id = fc.customer_id;

-- CTE 6: Rentals per month
WITH monthly_rentals AS (
  SELECT DATE_TRUNC('month', rental_date) AS rental_month, COUNT(*) AS rentals
  FROM rental
  GROUP BY rental_month
)
SELECT * FROM monthly_rentals ORDER BY rental_month;

-- CTE 7: Actor pairs in same film
WITH actor_pairs AS (
  SELECT fa1.actor_id AS actor1, fa2.actor_id AS actor2, fa1.film_id
  FROM film_actor fa1
  JOIN film_actor fa2 ON fa1.film_id = fa2.film_id
  WHERE fa1.actor_id < fa2.actor_id
)
SELECT a1.first_name || ' ' || a1.last_name AS actor1_name,
       a2.first_name || ' ' || a2.last_name AS actor2_name,
       ap.film_id
FROM actor_pairs ap
JOIN actor a1 ON ap.actor1 = a1.actor_id
JOIN actor a2 ON ap.actor2 = a2.actor_id;

-- CTE 8: Recursive employee hierarchy
WITH RECURSIVE employee_hierarchy AS (
  SELECT staff_id, first_name, last_name, reports_to
  FROM staff
  WHERE staff_id = 1 -- Manager ID

  UNION ALL

  SELECT s.staff_id, s.first_name, s.last_name, s.reports_to
  FROM staff s
  JOIN employee_hierarchy eh ON s.reports_to = eh.staff_id
)
SELECT * FROM employee_hierarchy;

--9. CTE: Customers with >2 rentals

WITH frequent_customers AS (
  SELECT customer_id, COUNT(*) AS rental_count
  FROM rental
  GROUP BY customer_id
  HAVING COUNT(*) > 2
)
SELECT c.*
FROM customer c
JOIN frequent_customers fc ON c.customer_id = fc.customer_id;
--10. CTE: Rentals per month

WITH monthly_rentals AS (
  SELECT DATE_TRUNC('month', rental_date) AS rental_month, COUNT(*) AS rentals
  FROM rental
  GROUP BY rental_month
)
SELECT * FROM monthly_rentals ORDER BY rental_month;
--11. CTE Self-Join: Actor pairs in same film

WITH actor_pairs AS (
  SELECT fa1.actor_id AS actor1, fa2.actor_id AS actor2, fa1.film_id
  FROM film_actor fa1
  JOIN film_actor fa2 ON fa1.film_id = fa2.film_id
  WHERE fa1.actor_id < fa2.actor_id
)
SELECT a1.first_name || ' ' || a1.last_name AS actor1_name,
       a2.first_name || ' ' || a2.last_name AS actor2_name,
       ap.film_id
FROM actor_pairs ap
JOIN actor a1 ON ap.actor1 = a1.actor_id
JOIN actor a2 ON ap.actor2 = a2.actor_id;
--12. Recursive CTE: Employee hierarchy

WITH RECURSIVE employee_hierarchy AS (
  SELECT staff_id, first_name, last_name, reports_to
  FROM staff
  WHERE staff_id = 1 -- Replace with manager ID

  UNION ALL

  SELECT s.staff_id, s.first_name, s.last_name, s.reports_to
  FROM staff s
  JOIN employee_hierarchy eh ON s.reports_to = eh.staff_id
)
SELECT * FROM employee_hierarchy;
