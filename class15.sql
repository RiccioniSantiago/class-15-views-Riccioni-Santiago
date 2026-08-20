-- ============================================================
-- TRABAJO PRÁCTICO - VIEWS
-- Base de datos: SAKILA
-- ============================================================

-- EJERCICIO 1
CREATE OR REPLACE VIEW list_of_customers AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_full_name,
    a.address,
    a.postal_code AS zip_code,
    a.phone,
    ci.city,
    co.country,
    CASE
        WHEN c.active = 1 THEN 'active'
        ELSE 'inactive'
    END AS status,
    c.store_id
FROM customer c
JOIN address a ON c.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
JOIN country co ON ci.country_id = co.country_id;

-- EJERCICIO 2
CREATE OR REPLACE VIEW film_details AS
SELECT
    f.film_id,
    f.title,
    f.description,
    GROUP_CONCAT(DISTINCT c.name ORDER BY c.name SEPARATOR ', ') AS category,
    f.rental_rate AS price,
    f.length,
    f.rating,
    GROUP_CONCAT(
        DISTINCT CONCAT(a.first_name, ' ', a.last_name)
        ORDER BY a.last_name, a.first_name
        SEPARATOR ', '
    ) AS actors
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
JOIN film_actor fa ON f.film_id = fa.film_id
JOIN actor a ON fa.actor_id = a.actor_id
GROUP BY
    f.film_id, f.title, f.description,
    f.rental_rate, f.length, f.rating;

-- EJERCICIO 3
CREATE OR REPLACE VIEW sales_by_film_category AS
SELECT
    c.name AS category,
    SUM(p.amount) AS total_rental
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
GROUP BY c.category_id, c.name;

-- EJERCICIO 4
CREATE OR REPLACE VIEW actor_information AS
SELECT
    a.actor_id,
    a.first_name,
    a.last_name,
    COUNT(fa.film_id) AS amount_of_films
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name;

-- EJERCICIO 5
-- Ejemplo de análisis de actor_info:
-- La subconsulta correlacionada cuenta las películas de cada actor.
--
-- SELECT
--     a.actor_id,
--     a.first_name,
--     a.last_name,
--     (
--         SELECT COUNT(*)
--         FROM film_actor fa
--         WHERE fa.actor_id = a.actor_id
--     ) AS film_count
-- FROM actor a;
--
-- La consulta principal recorre la tabla actor.
-- Para cada actor, la subconsulta busca en film_actor
-- los registros cuyo actor_id coincide con el actor actual.
-- COUNT(*) cuenta esos registros y AS film_count asigna
-- el nombre a la columna calculada.
--
-- La subconsulta es correlacionada porque utiliza
-- a.actor_id de la consulta exterior.
--
-- También puede resolverse con JOIN y GROUP BY:
--
-- SELECT
--     a.actor_id,
--     a.first_name,
--     a.last_name,
--     COUNT(fa.film_id) AS film_count
-- FROM actor a
-- LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
-- GROUP BY a.actor_id, a.first_name, a.last_name;

-- EJERCICIO 6 - MATERIALIZED VIEWS
-- Una materialized view almacena físicamente el resultado
-- de una consulta, a diferencia de una VIEW tradicional,
-- que normalmente almacena la definición de la consulta.
--
-- Se utilizan para mejorar el rendimiento de consultas
-- complejas, especialmente con JOIN, GROUP BY y agregaciones.
--
-- Ventaja: las consultas pueden ser mucho más rápidas.
-- Desventaja: los datos pueden quedar desactualizados y
-- necesitan un proceso de REFRESH.
--
-- DBMS con soporte de materialized views:
-- Oracle Database
-- PostgreSQL
-- IBM Db2
--
-- SQL Server posee mecanismos equivalentes, como indexed views.
-- MySQL no posee materialized views nativas tradicionales;
-- se pueden utilizar tablas de resumen, eventos, triggers
-- u otras técnicas similares.
--
-- Alternativas:
-- 1. Tablas de resumen.
-- 2. Índices.
-- 3. Optimización de consultas.
-- 4. Procedimientos almacenados.
-- 5. Sistemas de caché.

-- COMPROBACIÓN DE LAS VIEWS
SELECT * FROM list_of_customers;
SELECT * FROM film_details;
SELECT * FROM sales_by_film_category;
SELECT * FROM actor_information;

-- ============================================================
-- FIN DEL TRABAJO
-- ============================================================
