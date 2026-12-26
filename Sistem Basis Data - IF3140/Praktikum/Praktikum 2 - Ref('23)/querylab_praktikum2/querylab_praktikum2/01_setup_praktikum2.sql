-- ============================================================
-- IF3140 / Sistem Basis Data - Query Processing & Optimization Lab
-- PostgreSQL practice database (dvdrental-inspired)
--
-- Recommended: run this in a dedicated empty database, e.g.
--   CREATE DATABASE praktikum2_querylab;
-- Then reconnect to that database and execute this file.
--
-- The dataset is intentionally only lightly indexed (mostly PKs).
-- This is deliberate so EXPLAIN / EXPLAIN ANALYZE can demonstrate
-- Seq Scan, Index Scan, Hash Join, Nested Loop, sorting, aggregation,
-- correlated subqueries, and the impact of added indexes.
-- ============================================================

SET client_min_messages = warning;
SET synchronous_commit = off;

DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;
SET search_path = public;

-- ----------------------------
-- 1. MASTER / DIMENSION TABLES
-- ----------------------------

CREATE TABLE country (
    country_id   integer PRIMARY KEY,
    country      varchar(80) NOT NULL,
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE city (
    city_id      integer PRIMARY KEY,
    city         varchar(80) NOT NULL,
    country_id   integer NOT NULL REFERENCES country(country_id),
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE address (
    address_id   integer PRIMARY KEY,
    address      varchar(120) NOT NULL,
    address2     varchar(120),
    district     varchar(80),
    city_id      integer NOT NULL REFERENCES city(city_id),
    postal_code  varchar(20),
    phone        varchar(30),
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE store (
    store_id          integer PRIMARY KEY,
    manager_staff_id  integer,
    address_id        integer NOT NULL REFERENCES address(address_id),
    last_update       timestamp NOT NULL DEFAULT now()
);

CREATE TABLE staff (
    staff_id      integer PRIMARY KEY,
    first_name    varchar(45) NOT NULL,
    last_name     varchar(45) NOT NULL,
    address_id    integer NOT NULL REFERENCES address(address_id),
    email         varchar(100),
    store_id      integer NOT NULL REFERENCES store(store_id),
    active        boolean NOT NULL DEFAULT true,
    username      varchar(40) NOT NULL,
    password      varchar(100),
    last_update   timestamp NOT NULL DEFAULT now(),
    picture       bytea
);

ALTER TABLE store
    ADD CONSTRAINT fk_store_manager
    FOREIGN KEY (manager_staff_id) REFERENCES staff(staff_id);

CREATE TABLE customer (
    customer_id   integer PRIMARY KEY,
    store_id      integer NOT NULL REFERENCES store(store_id),
    first_name    varchar(45) NOT NULL,
    last_name     varchar(45) NOT NULL,
    email         varchar(100),
    address_id    integer NOT NULL REFERENCES address(address_id),
    activebool    boolean NOT NULL DEFAULT true,
    create_date   date NOT NULL,
    last_update   timestamp NOT NULL DEFAULT now(),
    active        integer NOT NULL DEFAULT 1
);

CREATE TABLE language (
    language_id  integer PRIMARY KEY,
    name         varchar(40) NOT NULL,
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE category (
    category_id  integer PRIMARY KEY,
    name         varchar(40) NOT NULL,
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE film (
    film_id           integer PRIMARY KEY,
    title             varchar(255) NOT NULL,
    description       text,
    release_year      integer,
    language_id       integer NOT NULL REFERENCES language(language_id),
    rental_duration   integer NOT NULL DEFAULT 3,
    rental_rate       numeric(5,2) NOT NULL,
    length            integer,
    replacement_cost  numeric(6,2) NOT NULL,
    rating            varchar(10),
    last_update       timestamp NOT NULL DEFAULT now(),
    special_features  text[],
    fulltext           tsvector
);

CREATE TABLE film_category (
    film_id      integer NOT NULL REFERENCES film(film_id),
    category_id  integer NOT NULL REFERENCES category(category_id),
    last_update  timestamp NOT NULL DEFAULT now(),
    PRIMARY KEY (film_id, category_id)
);

CREATE TABLE actor (
    actor_id     integer PRIMARY KEY,
    first_name   varchar(45) NOT NULL,
    last_name    varchar(45) NOT NULL,
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE film_actor (
    actor_id     integer NOT NULL REFERENCES actor(actor_id),
    film_id      integer NOT NULL REFERENCES film(film_id),
    last_update  timestamp NOT NULL DEFAULT now(),
    PRIMARY KEY (actor_id, film_id)
);

CREATE TABLE inventory (
    inventory_id integer PRIMARY KEY,
    film_id      integer NOT NULL REFERENCES film(film_id),
    store_id     integer NOT NULL REFERENCES store(store_id),
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE rental (
    rental_id    integer PRIMARY KEY,
    rental_date  timestamp NOT NULL,
    inventory_id integer NOT NULL REFERENCES inventory(inventory_id),
    customer_id  integer NOT NULL REFERENCES customer(customer_id),
    return_date  timestamp,
    staff_id     integer NOT NULL REFERENCES staff(staff_id),
    last_update  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE payment (
    payment_id   integer PRIMARY KEY,
    customer_id  integer NOT NULL REFERENCES customer(customer_id),
    staff_id     integer NOT NULL REFERENCES staff(staff_id),
    rental_id    integer NOT NULL REFERENCES rental(rental_id),
    amount       numeric(6,2) NOT NULL,
    payment_date timestamp NOT NULL
);

-- ----------------------------
-- 2. SMALL REFERENCE DATA
-- ----------------------------

INSERT INTO country(country_id, country)
SELECT g, 'Country ' || lpad(g::text, 2, '0')
FROM generate_series(1, 20) AS g;

INSERT INTO city(city_id, city, country_id)
SELECT g,
       'City ' || lpad(g::text, 3, '0'),
       ((g - 1) % 20) + 1
FROM generate_series(1, 400) AS g;

INSERT INTO address(address_id, address, address2, district, city_id, postal_code, phone)
SELECT g,
       g || ' Query Planner Street',
       CASE WHEN g % 7 = 0 THEN 'Unit ' || ((g % 30) + 1) ELSE NULL END,
       'District ' || ((g - 1) % 80 + 1),
       ((g - 1) % 400) + 1,
       lpad(((10000 + g) % 99999)::text, 5, '0'),
       '+62-22-' || lpad((1000000 + g)::text, 7, '0')
FROM generate_series(1, 30000) AS g;

INSERT INTO store(store_id, manager_staff_id, address_id)
SELECT g, NULL, g
FROM generate_series(1, 10) AS g;

INSERT INTO staff(staff_id, first_name, last_name, address_id, email, store_id, active, username, password)
SELECT g,
       CASE WHEN g = 2 THEN 'Michael' ELSE 'Staff' || g END,
       CASE WHEN g = 2 THEN 'Stone'   ELSE 'Operator' || g END,
       10 + g,
       'staff' || g || '@querylab.local',
       ((g - 1) % 10) + 1,
       true,
       CASE WHEN g = 2 THEN 'Mike' ELSE 'user' || lpad(g::text, 2, '0') END,
       md5('password-' || g)
FROM generate_series(1, 30) AS g;

UPDATE store s
SET manager_staff_id = ((s.store_id - 1) % 30) + 1;

INSERT INTO language(language_id, name) VALUES
(1,'English'), (2,'Indonesian'), (3,'Japanese'),
(4,'French'), (5,'German'), (6,'Spanish');

INSERT INTO category(category_id, name) VALUES
(1,'Action'), (2,'Animation'), (3,'Children'), (4,'Classics'),
(5,'Comedy'), (6,'Documentary'), (7,'Drama'), (8,'Family'),
(9,'Foreign'), (10,'Games'), (11,'Horror'), (12,'Music'),
(13,'New'), (14,'Sci-Fi'), (15,'Sports'), (16,'Travel');

-- ----------------------------
-- 3. CUSTOMERS
-- ----------------------------
-- 25,000 customers. 'Annie' occurs often enough to be selective but visible.

INSERT INTO customer(
    customer_id, store_id, first_name, last_name, email,
    address_id, activebool, create_date, active
)
SELECT g,
       ((g - 1) % 10) + 1,
       CASE
           WHEN g = 5 OR g % 500 = 5 THEN 'Annie'
           ELSE (ARRAY['Alex','Brian','Cathy','Diana','Evan','Fiona','George','Hannah',
                       'Ian','Julia','Kevin','Laura','Martin','Nina','Oscar','Paula',
                       'Quinn','Rina','Samuel','Tina','Umar','Vera','Wendy','Xavier',
                       'Yani','Zack'])[ ((g - 1) % 26) + 1 ]
       END,
       'Customer' || lpad(g::text, 5, '0'),
       'customer' || g || '@example.local',
       100 + g,
       (g % 20 <> 0),
       DATE '2006-01-01' + ((g * 17) % 365),
       CASE WHEN g % 20 <> 0 THEN 1 ELSE 0 END
FROM generate_series(1, 25000) AS g;

-- ----------------------------
-- 4. FILMS / CATEGORIES / ACTORS
-- ----------------------------
-- 8,000 films; descriptions deliberately contain searchable keywords.

INSERT INTO film(
    film_id, title, description, release_year, language_id,
    rental_duration, rental_rate, length, replacement_cost,
    rating, special_features, fulltext
)
SELECT g,
       'Film ' || lpad(g::text, 5, '0') || ' ' ||
       (ARRAY['Aurora','Binary','Cascade','Delta','Echo','Flux','Galaxy','Harbor'])[ ((g - 1) % 8) + 1 ],
       CASE
           WHEN g % 5 = 0 THEN 'A character-driven Drama about family, choices, and consequences.'
           WHEN g % 5 = 1 THEN 'A fast Action story with adventure and unexpected turns.'
           WHEN g % 5 = 2 THEN 'A light Comedy about friends and everyday problems.'
           WHEN g % 5 = 3 THEN 'A Documentary exploring technology and society.'
           ELSE 'A mysterious Sci-Fi journey across distant worlds.'
       END,
       1990 + (g % 36),
       ((g - 1) % 6) + 1,
       2 + (g % 6),
       1.99 + ((g % 6) * 0.50),
       60 + ((g * 7) % 141),
       9.99 + ((g % 20) * 1.25),
       (ARRAY['G','PG','PG-13','R','NC-17'])[ ((g - 1) % 5) + 1 ],
       CASE WHEN g % 3 = 0 THEN ARRAY['Trailers','Commentaries'] ELSE ARRAY['Trailers'] END,
       to_tsvector('simple',
           CASE
               WHEN g % 5 = 0 THEN 'drama family choices consequences'
               WHEN g % 5 = 1 THEN 'action adventure'
               WHEN g % 5 = 2 THEN 'comedy friends'
               WHEN g % 5 = 3 THEN 'documentary technology society'
               ELSE 'science fiction mystery'
           END)
FROM generate_series(1, 8000) AS g;

-- Every film has one primary category; every third film has a second category.
INSERT INTO film_category(film_id, category_id)
SELECT g, ((g - 1) % 16) + 1
FROM generate_series(1, 8000) AS g;

INSERT INTO film_category(film_id, category_id)
SELECT g, ((g + 6) % 16) + 1
FROM generate_series(1, 8000) AS g
WHERE g % 3 = 0
ON CONFLICT DO NOTHING;

INSERT INTO actor(actor_id, first_name, last_name)
SELECT g, 'Actor' || g, 'Surname' || ((g * 13) % 500)
FROM generate_series(1, 2000) AS g;

-- 5 actors per film, deterministic and duplicate-safe.
INSERT INTO film_actor(actor_id, film_id)
SELECT ((f * 31 + k * 97) % 2000) + 1, f
FROM generate_series(1, 8000) AS f
CROSS JOIN generate_series(1, 5) AS k
ON CONFLICT DO NOTHING;

-- ----------------------------
-- 5. INVENTORY / RENTALS / PAYMENTS
-- ----------------------------
-- 40,000 inventory rows (roughly five copies per film).

INSERT INTO inventory(inventory_id, film_id, store_id)
SELECT g,
       ((g - 1) % 8000) + 1,
       ((g * 7 - 1) % 10) + 1
FROM generate_series(1, 40000) AS g;

-- 200,000 rentals spread across roughly 6 months of 2007.
INSERT INTO rental(
    rental_id, rental_date, inventory_id, customer_id,
    return_date, staff_id
)
SELECT g,
       TIMESTAMP '2007-01-01 00:00:00'
         + ((g * 13) % 180) * INTERVAL '1 day'
         + ((g * 17) % 86400) * INTERVAL '1 second',
       ((g * 37 - 1) % 40000) + 1,
       CASE
           -- Seed a few hundred deterministic rows for the Annie + Mike + Drama
           -- + April filter used in the index/plan exercise.
           WHEN g % 630 = 0 THEN 5
           ELSE ((g * 53 - 1) % 25000) + 1
       END,
       TIMESTAMP '2007-01-01 00:00:00'
         + ((g * 13) % 180) * INTERVAL '1 day'
         + ((g * 17) % 86400) * INTERVAL '1 second'
         + (1 + (g % 10)) * INTERVAL '1 day',
       CASE
           WHEN g % 30 = 0 THEN 2  -- username 'Mike'
           ELSE ((g * 7 - 1) % 30) + 1
       END
FROM generate_series(1, 200000) AS g;

INSERT INTO payment(payment_id, customer_id, staff_id, rental_id, amount, payment_date)
SELECT r.rental_id,
       r.customer_id,
       r.staff_id,
       r.rental_id,
       round((1.49 + ((r.rental_id * 29) % 1200) / 100.0)::numeric, 2),
       r.rental_date + ((r.rental_id % 12) * INTERVAL '1 hour')
FROM rental r;

-- ----------------------------
-- 6. STATISTICS
-- ----------------------------
-- Deliberately NO extra secondary indexes here.
-- PK indexes exist automatically; filter columns such as username,
-- first_name, payment_date, description, customer_id on rental/payment,
-- etc. remain available for indexing experiments.

ANALYZE;

-- Restore normal durability behavior for the session.
SET synchronous_commit = on;

-- ----------------------------
-- 7. SANITY CHECKS
-- ----------------------------
SELECT 'country' AS table_name, count(*) AS rows FROM country
UNION ALL SELECT 'city', count(*) FROM city
UNION ALL SELECT 'address', count(*) FROM address
UNION ALL SELECT 'customer', count(*) FROM customer
UNION ALL SELECT 'staff', count(*) FROM staff
UNION ALL SELECT 'film', count(*) FROM film
UNION ALL SELECT 'film_category', count(*) FROM film_category
UNION ALL SELECT 'inventory', count(*) FROM inventory
UNION ALL SELECT 'rental', count(*) FROM rental
UNION ALL SELECT 'payment', count(*) FROM payment
ORDER BY table_name;

-- Useful rows expected by the practice exercises:
SELECT customer_id, first_name, last_name FROM customer WHERE customer_id = 5;
SELECT staff_id, first_name, last_name, username FROM staff WHERE username = 'Mike';
SELECT category_id, name FROM category WHERE name = 'Family';
