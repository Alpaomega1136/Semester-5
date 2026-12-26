-- ============================================================
-- PRACTICE SET: Query Processing and Optimization
-- Run after 01_setup_praktikum2.sql
-- ============================================================

-- In psql you can enable wall-clock timing with:
-- \timing on
-- In pgAdmin, use EXPLAIN (ANALYZE, BUFFERS, VERBOSE) and the Messages tab.

-- Recommended inspection format:
-- EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
-- <query>;

-- ============================================================
-- LATIHAN 1 - Tiga query, hasil semantik sama
-- Focus: direct JOIN vs CTE vs scalar correlated subqueries.
-- Compare planning time, execution time, scan nodes, loops, and cost.
-- ============================================================

-- Query A: direct joins
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    f.title AS film_title,
    c.first_name || ' ' || c.last_name AS customer_name,
    r.rental_date,
    s.first_name AS staff_name
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN customer c ON r.customer_id = c.customer_id
JOIN staff s ON r.staff_id = s.staff_id
WHERE c.customer_id = 5;

-- Query B: CTE
EXPLAIN (ANALYZE, BUFFERS)
WITH RentalDetail AS (
    SELECT r.rental_id, r.rental_date, r.customer_id, r.staff_id, i.film_id
    FROM rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    WHERE r.customer_id = 5
)
SELECT
    f.title AS film_title,
    c.first_name || ' ' || c.last_name AS customer_name,
    rd.rental_date,
    s.first_name AS staff_name
FROM RentalDetail rd
JOIN film f ON rd.film_id = f.film_id
JOIN customer c ON rd.customer_id = c.customer_id
JOIN staff s ON rd.staff_id = s.staff_id;

-- Query C: scalar subqueries
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    (SELECT title FROM film f WHERE f.film_id = i.film_id) AS film_title,
    (SELECT first_name || ' ' || last_name
       FROM customer c
      WHERE c.customer_id = r.customer_id) AS customer_name,
    r.rental_date,
    (SELECT first_name FROM staff s WHERE s.staff_id = r.staff_id) AS staff_name
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
WHERE r.customer_id = 5;

-- Tugas:
-- 1) Urutkan ketiganya berdasarkan execution time hasil mesin Anda.
-- 2) Identifikasi node paling mahal.
-- 3) Perhatikan "loops" pada SubPlan Query C.
-- 4) Jelaskan apakah CTE Query B di-inline oleh PostgreSQL Anda.


-- ============================================================
-- LATIHAN 2 - Seq Scan vs Index Scan + efektivitas index
-- Focus: query plan sebelum/sesudah CREATE INDEX.
-- ============================================================

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    p.payment_id,
    p.amount,
    p.payment_date,
    c.first_name,
    c.last_name,
    f.title AS judul_film,
    s.username AS nama_staf
FROM payment p
JOIN customer c ON p.customer_id = c.customer_id
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN staff s ON p.staff_id = s.staff_id
WHERE p.payment_date >= '2007-04-01'
  AND p.payment_date <  '2007-04-16'
  AND c.first_name = 'Annie'
  AND f.description LIKE '%Drama%'
  AND s.username = 'Mike';

-- Eksperimen A: index pada tabel sangat kecil.
CREATE INDEX idx_staff_username ON staff(username);
ANALYZE staff;

-- Jalankan EXPLAIN ANALYZE query di atas lagi.
-- Apakah PostgreSQL memakai idx_staff_username?
-- Jika tidak, jelaskan mengapa Seq Scan masih masuk akal untuk 30 baris staff.

-- Eksperimen B: index dengan selektivitas lebih relevan.
CREATE INDEX idx_customer_first_name ON customer(first_name);
CREATE INDEX idx_payment_date ON payment(payment_date);
ANALYZE customer;
ANALYZE payment;

-- Jalankan query lagi dan bandingkan scan type, cost, buffers, execution time.

-- Cleanup opsional agar eksperimen dapat diulang:
-- DROP INDEX IF EXISTS idx_staff_username;
-- DROP INDEX IF EXISTS idx_customer_first_name;
-- DROP INDEX IF EXISTS idx_payment_date;


-- ============================================================
-- LATIHAN 3 - Weak query / cari kelemahan tanpa langsung rewrite
-- Focus: LIKE, aggregation, average subquery, join order, indexes.
-- ============================================================

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    f.title,
    c.name AS category_name,
    SUM(p.amount) AS total_revenue
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
WHERE c.name LIKE '%Family%'
  AND f.length > (SELECT AVG(length) FROM film)
GROUP BY f.title, c.name
ORDER BY total_revenue DESC
LIMIT 5;

-- Tugas:
-- Temukan minimal 3 potensi kelemahan dari plan aktual Anda.
-- Contoh aspek yang boleh dianalisis: predicate selectivity, wildcard LIKE,
-- join cardinality, repeated scan, sort/top-N heapsort, dan index availability.


-- ============================================================
-- LATIHAN 4 - Hilangkan correlated subqueries
-- Focus: membuktikan pemrosesan lebih sederhana.
-- ============================================================

-- Query lambat / repetitif
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       (SELECT COUNT(*)
          FROM rental r
         WHERE r.customer_id = c.customer_id) AS total_rentals,
       (SELECT SUM(p.amount)
          FROM payment p
         WHERE p.customer_id = c.customer_id) AS total_payment,
       (SELECT SUM(f.length)
          FROM film f
          JOIN inventory i ON f.film_id = i.film_id
          JOIN rental r ON i.inventory_id = r.inventory_id
         WHERE r.customer_id = c.customer_id) AS total_length
FROM customer c
WHERE (SELECT COUNT(*) FROM rental r WHERE r.customer_id = c.customer_id) > 3
ORDER BY total_payment DESC;

-- Tugas Anda:
-- Tulis versi TANPA correlated subquery menggunakan JOIN + GROUP BY + HAVING.
-- Pastikan semantik total_rentals, total_payment, dan total_length tetap benar.
-- Hati-hati terhadap row multiplication ketika payment dan rental dijoin bersamaan.
-- Bandingkan EXPLAIN (ANALYZE, BUFFERS) kedua versi.


-- ============================================================
-- LATIHAN 5 - Revenue per kota dan film
-- Focus: aggregation pipeline, view/materialized view, pre-aggregation.
-- ============================================================

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    ci.city,
    f.title,
    SUM(p.amount) AS total_revenue
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN customer c ON p.customer_id = c.customer_id
JOIN address a ON c.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
GROUP BY ci.city, f.title
ORDER BY total_revenue DESC
LIMIT 10;

-- Tugas:
-- Buat dua alternatif berbeda, misalnya:
--   (1) pre-aggregate payment/rental/inventory terlebih dahulu;
--   (2) materialized view untuk laporan yang sering dibaca.
-- Ukur trade-off read speed vs maintenance/storage.


-- ============================================================
-- LATIHAN 6 - Tiga bentuk query revenue per genre
-- Focus: direct join vs derived table vs CTE.
-- ============================================================

-- Bentuk 1: direct join
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.name AS category_name,
       SUM(p.amount) AS total_revenue
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film_category fc ON i.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY total_revenue DESC;

-- Bentuk 2: derived table
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.name AS category_name,
       SUM(fp.amount) AS total_revenue
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN (
    SELECT p.amount, i.film_id
    FROM payment p
    JOIN rental r ON p.rental_id = r.rental_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
) fp ON fc.film_id = fp.film_id
GROUP BY c.name
ORDER BY total_revenue DESC;

-- Bentuk 3: CTE
EXPLAIN (ANALYZE, BUFFERS)
WITH film_revenue AS (
    SELECT i.film_id, p.amount
    FROM payment p
    JOIN rental r ON p.rental_id = r.rental_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
)
SELECT c.name AS category_name,
       SUM(fr.amount) AS total_revenue
FROM film_revenue fr
JOIN film_category fc ON fr.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY total_revenue DESC;

-- Tugas:
-- Bandingkan estimated cost, actual time, rows, buffers, join algorithms,
-- dan apakah planner menghasilkan plan yang identik/sangat mirip.


-- ============================================================
-- BONUS - Paksa join method untuk memahami Nested Loop/Hash/Merge Join
-- Jangan gunakan setting ini untuk "optimasi" produksi; hanya untuk belajar.
-- ============================================================

-- Hash Join experiment
SET enable_nestloop = off;
SET enable_mergejoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*)
FROM rental r
JOIN customer c ON r.customer_id = c.customer_id;
RESET enable_nestloop;
RESET enable_mergejoin;

-- Merge Join experiment
SET enable_nestloop = off;
SET enable_hashjoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*)
FROM rental r
JOIN customer c ON r.customer_id = c.customer_id;
RESET enable_nestloop;
RESET enable_hashjoin;

-- Nested Loop experiment
SET enable_hashjoin = off;
SET enable_mergejoin = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*)
FROM rental r
JOIN customer c ON r.customer_id = c.customer_id
WHERE c.customer_id BETWEEN 1 AND 5;
RESET enable_hashjoin;
RESET enable_mergejoin;
