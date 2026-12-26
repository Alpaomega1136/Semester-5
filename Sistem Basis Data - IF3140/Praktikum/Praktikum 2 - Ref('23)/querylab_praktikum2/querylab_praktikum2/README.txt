PRAKTIKUM 2 QUERY PROCESSING & OPTIMIZATION - POSTGRESQL QUERYLAB
================================================================

Files:
1. 01_setup_praktikum2.sql
   Creates a dvdrental-like schema and synthetic data:
   - 20 countries
   - 400 cities
   - 30,000 addresses
   - 10 stores
   - 30 staff
   - 25,000 customers
   - 8,000 films
   - 40,000 inventory rows
   - 200,000 rentals
   - 200,000 payments

2. 02_latihan_praktikum2.sql
   Contains six practice sections plus a join-algorithm bonus.

Recommended setup in PostgreSQL:

A. Create a dedicated database (run from postgres database / pgAdmin):

   CREATE DATABASE praktikum2_querylab;

B. Reconnect to database "praktikum2_querylab".

C. Execute 01_setup_praktikum2.sql.
   Note: it DROPS and recreates schema public in the CURRENT database,
   so do not run it in a database containing important data.

D. Execute sections of 02_latihan_praktikum2.sql one at a time.

Useful commands:

psql:
   \timing on

Recommended EXPLAIN:
   EXPLAIN (ANALYZE, BUFFERS)
   SELECT ...;

What to inspect in a plan:
- estimated cost: cost=startup..total
- estimated rows vs actual rows
- actual time
- loops
- Seq Scan / Index Scan / Bitmap Heap Scan
- Nested Loop / Hash Join / Merge Join
- HashAggregate / GroupAggregate
- Sort Method and memory
- Buffers: shared hit / read
- Planning Time and Execution Time

Why only light indexing?
The dataset intentionally starts mostly with primary-key indexes only. This lets
students add/drop secondary indexes and observe whether PostgreSQL actually
changes its plan. A small table such as staff may remain a Seq Scan even after
an index is added, because scanning 30 rows can be cheaper than traversing an
index.
