# Soal 1 - Who Ran It Better?
## Query Peter
```
praktikum2_querylab=# EXPlain Analyze
praktikum2_querylab-# SELECT f.title AS film_title, c.first_name || ' ' || c.last_name AS customer_name, r.rental_date, s.first_name AS staff_name FROM rental r JOIN inventory i ON r.inventory_id = i.inventory_id JOIN film f ON i.film_id = f.film_id JOIN customer c ON r.customer_id = c.customer_id JOIN staff s ON r.staff_id = s.staff_id WHERE c.customer_id = 5;
                                                                          QUERY PLAN
---------------------------------------------------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1002.53..5241.74 rows=327 width=64) (actual time=0.954..181.998 rows=325.00 loops=1)
   Workers Planned: 1
   Workers Launched: 1
   Buffers: shared hit=3824
   ->  Hash Join  (cost=2.54..4209.04 rows=192 width=64) (actual time=0.111..10.454 rows=162.50 loops=2)
         Hash Cond: (r.staff_id = s.staff_id)
         Buffers: shared hit=3824
         ->  Nested Loop  (cost=0.86..4205.83 rows=192 width=48) (actual time=0.074..10.339 rows=162.50 loops=2)
               Buffers: shared hit=3823
               ->  Nested Loop  (cost=0.57..4195.13 rows=192 width=33) (actual time=0.060..10.231 rows=162.50 loops=2)
                     Buffers: shared hit=3820
                     ->  Nested Loop  (cost=0.29..4132.40 rows=192 width=20) (actual time=0.053..9.657 rows=162.50 loops=2)
                           Buffers: shared hit=2845
                           ->  Parallel Seq Scan on rental r  (cost=0.00..3340.59 rows=192 width=20) (actual time=0.039..8.920 rows=162.50 loops=2)
                                 Filter: (customer_id = 5)
                                 Rows Removed by Filter: 99838
                                 Buffers: shared hit=1870
                           ->  Index Scan using inventory_pkey on inventory i  (cost=0.29..4.12 rows=1 width=8) (actual time=0.004..0.004 rows=1.00 loops=325)
                                 Index Cond: (inventory_id = r.inventory_id)
                                 Index Searches: 325
                                 Buffers: shared hit=975
                     ->  Index Scan using film_pkey on film f  (cost=0.28..0.33 rows=1 width=21) (actual time=0.003..0.003 rows=1.00 loops=325)
                           Index Cond: (film_id = i.film_id)
                           Index Searches: 325
                           Buffers: shared hit=975
               ->  Materialize  (cost=0.29..8.31 rows=1 width=23) (actual time=0.000..0.000 rows=1.00 loops=325)
                     Storage: Memory  Maximum Storage: 17kB
                     Buffers: shared hit=3
                     ->  Index Scan using customer_pkey on customer c  (cost=0.29..8.30 rows=1 width=23) (actual time=0.017..0.018 rows=1.00 loops=1)
                           Index Cond: (customer_id = 5)
                           Index Searches: 1
                           Buffers: shared hit=3
         ->  Hash  (cost=1.30..1.30 rows=30 width=11) (actual time=0.052..0.053 rows=30.00 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 10kB
               Buffers: shared hit=1
               ->  Seq Scan on staff s  (cost=0.00..1.30 rows=30 width=11) (actual time=0.030..0.034 rows=30.00 loops=1)
                     Buffers: shared hit=1
 Planning:
   Buffers: shared hit=16
 Planning Time: 1.078 ms
 Execution Time: 182.228 ms
(41 rows)


Time: 184.851 ms
```
### kelebihan :
Query menggunakan Join secara langsung sehingga PostgreSQL dapat mengoptimalkan ururtan join dengan baik. Lookup terhadap customer hanya dilakukan sekali menggunakan `Index Scan`, kemudian hasilnya di-`Materialize` untuk digunakan kembali. Tabel staff yang kecil juga hanya dibaca sekali kemudian dibuat menjadi hash table untuk proses `Hash Join`.

### Kekurangan :
Query masih melakukan `Parallel Seq Scan` terhadap tabel rental karena belum terdapat index yang sesuai pada `customer_id`. Akibatnya, hampir seluruh baris rental harus diperiksa meskipun hanya 325 baris yang memenuhi kondisi.

## Query Brian 
```
praktikum2_querylab=# Explain Analyze
praktikum2_querylab-# WITH RentalDetail AS ( SELECT r.rental_id, r.rental_date, r.customer_id, r.staff_id, i.film_id FROM rental r JOIN inventory i ON r.inventory_id = i.inventory_id WHERE r.customer_id = 5 ) SELECT f.title AS film_title, c.first_name || ' ' || c.last_name AS customer_name, rd.rental_date, s.first_name AS staff_name FROM RentalDetail rd JOIN film f ON rd.film_id = f.film_id JOIN customer c ON rd.customer_id = c.customer_id JOIN staff s ON rd.staff_id = s.staff_id;
                                                                          QUERY PLAN
---------------------------------------------------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1002.53..5241.74 rows=327 width=64) (actual time=0.949..179.320 rows=325.00 loops=1)
   Workers Planned: 1
   Workers Launched: 1
   Buffers: shared hit=3824
   ->  Hash Join  (cost=2.54..4209.04 rows=192 width=64) (actual time=0.087..8.273 rows=162.50 loops=2)
         Hash Cond: (r.staff_id = s.staff_id)
         Buffers: shared hit=3824
         ->  Nested Loop  (cost=0.86..4205.83 rows=192 width=48) (actual time=0.060..8.172 rows=162.50 loops=2)
               Buffers: shared hit=3823
               ->  Nested Loop  (cost=0.57..4195.13 rows=192 width=33) (actual time=0.047..8.075 rows=162.50 loops=2)
                     Buffers: shared hit=3820
                     ->  Nested Loop  (cost=0.29..4132.40 rows=192 width=20) (actual time=0.040..7.590 rows=162.50 loops=2)
                           Buffers: shared hit=2845
                           ->  Parallel Seq Scan on rental r  (cost=0.00..3340.59 rows=192 width=20) (actual time=0.029..6.942 rows=162.50 loops=2)
                                 Filter: (customer_id = 5)
                                 Rows Removed by Filter: 99838
                                 Buffers: shared hit=1870
                           ->  Index Scan using inventory_pkey on inventory i  (cost=0.29..4.12 rows=1 width=8) (actual time=0.003..0.003 rows=1.00 loops=325)
                                 Index Cond: (inventory_id = r.inventory_id)
                                 Index Searches: 325
                                 Buffers: shared hit=975
                     ->  Index Scan using film_pkey on film f  (cost=0.28..0.33 rows=1 width=21) (actual time=0.003..0.003 rows=1.00 loops=325)
                           Index Cond: (film_id = i.film_id)
                           Index Searches: 325
                           Buffers: shared hit=975
               ->  Materialize  (cost=0.29..8.31 rows=1 width=23) (actual time=0.000..0.000 rows=1.00 loops=325)
                     Storage: Memory  Maximum Storage: 17kB
                     Buffers: shared hit=3
                     ->  Index Scan using customer_pkey on customer c  (cost=0.29..8.30 rows=1 width=23) (actual time=0.017..0.019 rows=1.00 loops=1)
                           Index Cond: (customer_id = 5)
                           Index Searches: 1
                           Buffers: shared hit=3
         ->  Hash  (cost=1.30..1.30 rows=30 width=11) (actual time=0.035..0.036 rows=30.00 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 10kB
               Buffers: shared hit=1
               ->  Seq Scan on staff s  (cost=0.00..1.30 rows=30 width=11) (actual time=0.017..0.022 rows=30.00 loops=1)
                     Buffers: shared hit=1
 Planning:
   Buffers: shared hit=16
 Planning Time: 0.757 ms
 Execution Time: 179.449 ms
(41 rows)


Time: 181.519 ms
```
### Kelebihan :
Struktur CTE dapat membuat query lebih mudah dibaca karena proses pengambilan rental dan inventory dipisahkan secara logis. Namun PostgreSQL berhasil melakukan CTE inlining sehingga abstraksi tersebut tidak menimbulkan overhead tambahan dan menghasilkan execution plan yang sama dengan query Peter.

### Kekurangan :
Query tetap mengalami `Parallel Seq Scan` pada rental dan harus memeriksa hampir seluruh tabel sebelum menemukan rental milik customer 5. Walaupun CTE meningkatkan keterbacaan, dalam kasus sederhana ini CTE tidak memberikan peningkatan performa dibanding JOIN langsung karena optimizer menghasilkan plan yang sama.

## Query  Stewie
```
praktikum2_querylab=# Explain analyze
praktikum2_querylab-# SELECT (SELECT title FROM film f WHERE f.film_id = i.film_id) AS film_title, (SELECT first_name || ' ' || last_name FROM customer c WHERE c.customer_id = r.customer_id) AS customer_name, r.rental_date, (SELECT first_name FROM staff s WHERE s.staff_id = r.staff_id) AS staff_name FROM rental r JOIN inventory i ON r.inventory_id = i.inventory_id WHERE r.customer_id = 5;
                                                                 QUERY PLAN
---------------------------------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.29..11046.19 rows=327 width=664) (actual time=0.876..146.269 rows=325.00 loops=1)
   Workers Planned: 1
   Workers Launched: 1
   Buffers: shared hit=5120
   ->  Nested Loop  (cost=0.29..4132.40 rows=192 width=20) (actual time=0.061..9.977 rows=162.50 loops=2)
         Buffers: shared hit=2845
         ->  Parallel Seq Scan on rental r  (cost=0.00..3340.59 rows=192 width=20) (actual time=0.039..9.150 rows=162.50 loops=2)
               Filter: (customer_id = 5)
               Rows Removed by Filter: 99838
               Buffers: shared hit=1870
         ->  Index Scan using inventory_pkey on inventory i  (cost=0.29..4.12 rows=1 width=8) (actual time=0.004..0.004 rows=1.00 loops=325)
               Index Cond: (inventory_id = r.inventory_id)
               Index Searches: 325
               Buffers: shared hit=975
   SubPlan 1
     ->  Index Scan using film_pkey on film f  (cost=0.28..8.30 rows=1 width=17) (actual time=0.003..0.003 rows=1.00 loops=325)
           Index Cond: (film_id = i.film_id)
           Index Searches: 325
           Buffers: shared hit=975
   SubPlan 2
     ->  Index Scan using customer_pkey on customer c  (cost=0.29..8.31 rows=1 width=32) (actual time=0.002..0.002 rows=1.00 loops=325)
           Index Cond: (customer_id = r.customer_id)
           Index Searches: 325
           Buffers: shared hit=975
   SubPlan 3
     ->  Seq Scan on staff s  (cost=0.00..1.38 rows=1 width=7) (actual time=0.002..0.004 rows=1.00 loops=325)
           Filter: (staff_id = r.staff_id)
           Rows Removed by Filter: 29
           Buffers: shared hit=325
 Planning:
   Buffers: shared hit=6
 Planning Time: 0.745 ms
 Execution Time: 146.414 ms
(33 rows)


Time: 148.232 ms
```

### Kelebihan :
bentuk subquery cukup mudah dipahami secara konseptual karena setiap atribut dicari secara terpisah. Pada satu pengujian ini execution time aktualnya memang paling kecil (`146.414 ms`).

### Kekurangan :
mempunyai tiga `SubPlan` yang dieksekusi berulang. Film lookup dilakukan 325 kali, customer lookup 325 kali, dan `Seq Scan` staff juga 325 kali. Buffer access lebih tinggi (`5120`) dan estimated cost hampir dua kali Peter/Brian. Struktur seperti ini berpotensi semakin buruk ketika jumlah result row meningkat.

## Konklusi Ahkir dan Justifikasi
Berdasarkan hasil `EXPLAIN ANALYZE`, query Peter dan Brian memiliki execution plan yang hampir identik, dengan estimated cost maksimum sebesar `5241.74` dan penggunaan shared buffer sebanyak `3824`. PostgreSQL juga mampu mengoptimalkan CTE pada query Brian sehingga tidak menimbulkan overhead tambahan dibandingkan query Peter. Pada kedua query tersebut, data customer hanya diakses satu kali kemudian di-`Materialize` untuk digunakan kembali, sedangkan tabel staff hanya di-scan satu kali dan diproses menggunakan `Hash Join`.

Query Stewie memang memperoleh execution time aktual paling rendah pada pengujian ini, yaitu `146.414 ms`, dibandingkan Brian `179.449 ms` dan Peter `182.228 ms`. Namun, execution plan Stewie memiliki estimated cost yang jauh lebih tinggi, yaitu `11046.19`, serta penggunaan shared buffer yang lebih besar (`5120`). Hal ini disebabkan oleh penggunaan beberapa SubPlan yang dieksekusi berulang untuk setiap hasil rental, seperti pencarian film dan customer sebanyak 325 kali serta Sequential Scan pada staff sebanyak 325 kali. Oleh karena itu, waktu eksekusi Stewie yang lebih rendah pada satu pengujian belum cukup untuk menunjukkan bahwa struktur query tersebut lebih efisien karena dapat dipengaruhi oleh kondisi cache dan runtime.

Secara keseluruhan, query Peter dan Brian lebih baik dari sisi struktur dan efisiensi pemrosesan. Keduanya menghasilkan plan yang sama sehingga secara performa tidak terdapat perbedaan yang signifikan. Jika mempertimbangkan kesederhanaan query, Peter lebih sederhana karena menggunakan JOIN secara langsung, sedangkan Brian memiliki kelebihan dari sisi keterbacaan dan modularitas melalui penggunaan CTE.

# Soal 2 - Annie and Mike
## Jelaskan perbedaan Sequential Scan dan Index Scan (jawab dengan singkat, padat, dan jelas) 
**Sequential Scan** membaca seluruh baris pada tabel secara berurutan untuk mencari data yang memenuhi kondisi. Metode ini cocok ketika sebagian besar data dibutuhkan atau ukuran tabel relatif kecil.

**Index Scan** menggunakan struktur index untuk langsung mencari baris yang memenuhi kondisi tanpa membaca seluruh tabel. Metode ini lebih efektif ketika hanya sebagian kecil data yang dibutuhkan dan kolom pencarian memiliki index.

## Jelaskan perbedaan antara EXPLAIN dan EXPLAIN ANALYZE (jawab dengan singkat, padat, dan jelas) 
**EXPLAIN** hanya menampilkan perkiraan query plan yang akan digunakan PostgreSQL, termasuk estimated cost dan jumlah baris, tanpa benar-benar mengeksekusi query.

**EXPLAIN ANALYZE** benar-benar menjalankan query dan menampilkan query plan beserta nilai aktual seperti execution time, actual rows, dan jumlah loops, sehingga dapat digunakan untuk mengevaluasi performa query secara nyata.
## Jelaskan kondisi yang ideal untuk query plan Nested Loop, Hash, dan Merge Join (jawab dengan singkat, padat, dan jelas)
**Nested Loop Join** ideal ketika salah satu tabel berukuran kecil dan tabel lainnya memiliki index pada kolom join, sehingga pencarian pasangan baris dapat dilakukan dengan cepat.

**Hash Join** ideal untuk operasi equality join (`=`) pada data berukuran sedang hingga besar, terutama ketika tidak tersedia index yang sesuai. Salah satu tabel dibuat menjadi hash table untuk mempercepat pencarian pasangan.

**Merge Join** ideal ketika kedua input sudah terurut berdasarkan kolom join atau dapat diurutkan dengan biaya rendah. Metode ini efektif untuk dataset besar dan dapat digunakan pada equality maupun beberapa kondisi range join.

## Hasil Query Plan
```
praktikum2_querylab=# EXPLAIN ANALYZE SELECT p.payment_id, p.amount, p.payment_date, c.first_name, c.last_name, f.title AS judul_film, s.username AS nama_staf FROM payment p JOIN customer c ON p.customer_id = c.customer_id JOIN rental r ON p.rental_id = r.rental_id JOIN inventory i ON r.inventory_id = i.inventory_id JOIN film f ON i.film_id = f.film_id JOIN staff s ON p.staff_id = s.staff_id WHERE p.payment_date >= '2007-04-01' AND p.payment_date <= '2007-04-15' AND c.first_name = 'Annie' AND f.description LIKE '%Drama%' AND s.username = 'Mike';
                                                                                          QUERY PLAN                                                                                        
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Nested Loop  (cost=1002.67..4391.00 rows=1 width=60) (actual time=1.370..139.381 rows=159.00 loops=1)
   Buffers: shared hit=9728
   ->  Nested Loop  (cost=1002.38..4390.67 rows=1 width=47) (actual time=1.349..138.595 rows=159.00 loops=1)
         Buffers: shared hit=9251
         ->  Nested Loop  (cost=1002.09..4390.35 rows=1 width=47) (actual time=1.332..137.620 rows=159.00 loops=1)
               Buffers: shared hit=8774
               ->  Gather  (cost=1001.67..4389.28 rows=1 width=47) (actual time=1.315..136.471 rows=159.00 loops=1)
                     Workers Planned: 1
                     Workers Launched: 1
                     Buffers: shared hit=8138
                     ->  Nested Loop  (cost=1.67..3389.18 rows=1 width=47) (actual time=0.150..14.976 rows=79.50 loops=2)
                           Buffers: shared hit=8138
                           ->  Hash Join  (cost=1.39..3263.82 rows=298 width=32) (actual time=0.077..11.568 rows=1111.00 loops=2)
                                 Hash Cond: (p.staff_id = s.staff_id)
                                 Buffers: shared hit=1472
                                 ->  Parallel Seq Scan on payment p  (cost=0.00..3235.71 rows=8921 width=30) (actual time=0.010..10.527 rows=7731.50 loops=2)
                                       Filter: ((payment_date >= '2007-04-01 00:00:00'::timestamp without time zone) AND (payment_date <= '2007-04-15 00:00:00'::timestamp without time zone))
                                       Rows Removed by Filter: 92268
                                       Buffers: shared hit=1471
                                 ->  Hash  (cost=1.38..1.38 rows=1 width=10) (actual time=0.044..0.045 rows=1.00 loops=1)
                                       Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                       Buffers: shared hit=1
                                       ->  Seq Scan on staff s  (cost=0.00..1.38 rows=1 width=10) (actual time=0.019..0.023 rows=1.00 loops=1)
                                             Filter: ((username)::text = 'Mike'::text)
                                             Rows Removed by Filter: 29
                                             Buffers: shared hit=1
                           ->  Index Scan using customer_pkey on customer c  (cost=0.29..0.42 rows=1 width=23) (actual time=0.003..0.003 rows=0.07 loops=2222)
                                 Index Cond: (customer_id = p.customer_id)
                                 Filter: ((first_name)::text = 'Annie'::text)
                                 Rows Removed by Filter: 1
                                 Index Searches: 2222
                                 Buffers: shared hit=6666
               ->  Index Scan using rental_pkey on rental r  (cost=0.42..1.08 rows=1 width=8) (actual time=0.007..0.007 rows=1.00 loops=159)
                     Index Cond: (rental_id = p.rental_id)
                     Index Searches: 159
                     Buffers: shared hit=636
         ->  Index Scan using inventory_pkey on inventory i  (cost=0.29..0.31 rows=1 width=8) (actual time=0.006..0.006 rows=1.00 loops=159)
               Index Cond: (inventory_id = r.inventory_id)
               Index Searches: 159
               Buffers: shared hit=477
   ->  Index Scan using film_pkey on film f  (cost=0.28..0.33 rows=1 width=21) (actual time=0.004..0.004 rows=1.00 loops=159)
         Index Cond: (film_id = i.film_id)
         Filter: (description ~~ '%Drama%'::text)
         Index Searches: 159
         Buffers: shared hit=477
 Planning:
   Buffers: shared hit=42
 Planning Time: 2.700 ms
 Execution Time: 139.697 ms
(49 rows)


Time: 145.644 ms
```

## Hasil Query Perbaikan
```
praktikum2_querylab=# CREATE INDEX idx_staff on staff(username);
CREATE INDEX
Time: 8.505 ms
```

## Hasil Query Plan setelah Perbaikan 
```
praktikum2_querylab=# EXPLAIN ANALYZE SELECT p.payment_id, p.amount, p.payment_date, c.first_name, c.last_name, f.title AS judul_film, s.username AS nama_staf FROM payment p JOIN customer c ON p.customer_id = c.customer_id JOIN rental r ON p.rental_id = r.rental_id JOIN inventory i ON r.inventory_id = i.inventory_id JOIN film f ON i.film_id = f.film_id JOIN staff s ON p.staff_id = s.staff_id WHERE p.payment_date >= '2007-04-01' AND p.payment_date <= '2007-04-15' AND c.first_name = 'Annie' AND f.description LIKE '%Drama%' AND s.username = 'Mike';
                                                                                          QUERY PLAN                                                                                        
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Nested Loop  (cost=1002.67..4391.00 rows=1 width=60) (actual time=1.350..148.987 rows=159.00 loops=1)
   Buffers: shared hit=9728
   ->  Nested Loop  (cost=1002.38..4390.67 rows=1 width=47) (actual time=1.329..148.283 rows=159.00 loops=1)
         Buffers: shared hit=9251
         ->  Nested Loop  (cost=1002.09..4390.35 rows=1 width=47) (actual time=1.314..147.361 rows=159.00 loops=1)
               Buffers: shared hit=8774
               ->  Gather  (cost=1001.67..4389.28 rows=1 width=47) (actual time=1.296..146.370 rows=159.00 loops=1)
                     Workers Planned: 1
                     Workers Launched: 1
                     Buffers: shared hit=8138
                     ->  Nested Loop  (cost=1.67..3389.18 rows=1 width=47) (actual time=0.137..12.338 rows=79.50 loops=2)
                           Buffers: shared hit=8138
                           ->  Hash Join  (cost=1.39..3263.82 rows=298 width=32) (actual time=0.065..9.425 rows=1111.00 loops=2)
                                 Hash Cond: (p.staff_id = s.staff_id)
                                 Buffers: shared hit=1472
                                 ->  Parallel Seq Scan on payment p  (cost=0.00..3235.71 rows=8921 width=30) (actual time=0.011..8.509 rows=7731.50 loops=2)
                                       Filter: ((payment_date >= '2007-04-01 00:00:00'::timestamp without time zone) AND (payment_date <= '2007-04-15 00:00:00'::timestamp without time zone))
                                       Rows Removed by Filter: 92268
                                       Buffers: shared hit=1471
                                 ->  Hash  (cost=1.38..1.38 rows=1 width=10) (actual time=0.082..0.083 rows=1.00 loops=1)
                                       Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                       Buffers: shared hit=1
                                       ->  Seq Scan on staff s  (cost=0.00..1.38 rows=1 width=10) (actual time=0.067..0.072 rows=1.00 loops=1)
                                             Filter: ((username)::text = 'Mike'::text)
                                             Rows Removed by Filter: 29
                                             Buffers: shared hit=1
                           ->  Index Scan using customer_pkey on customer c  (cost=0.29..0.42 rows=1 width=23) (actual time=0.002..0.002 rows=0.07 loops=2222)
                                 Index Cond: (customer_id = p.customer_id)
                                 Filter: ((first_name)::text = 'Annie'::text)
                                 Rows Removed by Filter: 1
                                 Index Searches: 2222
                                 Buffers: shared hit=6666
               ->  Index Scan using rental_pkey on rental r  (cost=0.42..1.08 rows=1 width=8) (actual time=0.006..0.006 rows=1.00 loops=159)
                     Index Cond: (rental_id = p.rental_id)
                     Index Searches: 159
                     Buffers: shared hit=636
         ->  Index Scan using inventory_pkey on inventory i  (cost=0.29..0.31 rows=1 width=8) (actual time=0.005..0.005 rows=1.00 loops=159)
               Index Cond: (inventory_id = r.inventory_id)
               Index Searches: 159
               Buffers: shared hit=477
   ->  Index Scan using film_pkey on film f  (cost=0.28..0.33 rows=1 width=21) (actual time=0.004..0.004 rows=1.00 loops=159)
         Index Cond: (film_id = i.film_id)
         Filter: (description ~~ '%Drama%'::text)
         Index Searches: 159
         Buffers: shared hit=477
 Planning:
   Buffers: shared hit=51 read=1 dirtied=2
 Planning Time: 2.484 ms
 Execution Time: 149.162 ms
(49 rows)


Time: 153.509 ms
```

## Konklusi ahkir
Setelah dilakukan penambahan index `idx_staff` pada kolom `username`, tidak terjadi perubahan pada query plan. PostgreSQL tetap menggunakan `Sequential Scan` pada tabel `staff` dengan cost `0.00..1.38`, baik sebelum maupun sesudah penambahan index.

Hal ini terjadi karena tabel `staff` hanya memiliki 30 baris sehingga ukurannya sangat kecil. PostgreSQL memperkirakan bahwa membaca seluruh tabel secara langsung menggunakan Sequential Scan memiliki biaya yang lebih rendah dibandingkan menggunakan index, karena penggunaan index juga membutuhkan proses pencarian pada struktur index dan pengambilan data dari tabel.

Hal tersebut juga terlihat dari estimated cost keseluruhan query yang tetap sama, yaitu `1002.67..4391.00`. Oleh karena itu, meskipun index pada `staff(username)` berhasil dibuat, optimizer memilih untuk tidak menggunakannya karena Sequential Scan dinilai lebih efisien untuk ukuran tabel tersebut.

# Soal 3 - Weaky Query

## Hasil Query Plan dan Time Executing
```
praktikum2_querylab=# Explain analyze SELECT F.title, C.name AS category_name, SUM(P.amount) AS total_revenue FROM film AS F JOIN film_category AS FC ON F.film_id = FC.film_id JOIN category AS C ON FC.category_id = C.category_id JOIN inventory AS I ON F.film_id = I.film_id JOIN rental AS R ON I.inventory_id = R.inventory_id JOIN payment AS P ON R.rental_id = P.rental_id WHERE C.name LIKE '%Family%' AND F.length > ( SELECT AVG(length) FROM film ) GROUP BY F.title, C.name ORDER BY total_revenue DESC LIMIT 5;
                                                                                             QUERY PLAN                                                                                     
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=9950.43..9950.45 rows=5 width=56) (actual time=178.409..183.118 rows=5.00 loops=1)
   Buffers: shared hit=5896
   InitPlan 1
     ->  Aggregate  (cost=343.00..343.01 rows=1 width=32) (actual time=2.907..2.909 rows=1.00 loops=1)
           Buffers: shared hit=243
           ->  Seq Scan on film  (cost=0.00..323.00 rows=8000 width=4) (actual time=0.038..0.729 rows=8000.00 loops=1)
                 Buffers: shared hit=243
   ->  Sort  (cost=9607.42..9614.09 rows=2667 width=56) (actual time=178.406..183.111 rows=5.00 loops=1)
         Sort Key: (sum(p.amount)) DESC
         Sort Method: top-N heapsort  Memory: 25kB
         Buffers: shared hit=5896
         ->  Finalize HashAggregate  (cost=9529.78..9563.12 rows=2667 width=56) (actual time=178.059..182.930 rows=333.00 loops=1)
               Group Key: f.title, c.name
               Batches: 1  Memory Usage: 241kB
               Buffers: shared hit=5896
               ->  Gather  (cost=8997.71..9484.44 rows=4534 width=56) (actual time=118.459..182.340 rows=333.00 loops=1)
                     Workers Planned: 1
                     Workers Launched: 1
                     Buffers: shared hit=5896
                     ->  Partial HashAggregate  (cost=7997.71..8031.04 rows=2667 width=56) (actual time=57.067..57.160 rows=166.50 loops=2)
                           Group Key: f.title, c.name
                           Batches: 1  Memory Usage: 241kB
                           Buffers: shared hit=5653
                           Worker 0:  Batches: 1  Memory Usage: 97kB
                           ->  Parallel Hash Join  (cost=4865.36..7973.22 rows=3265 width=30) (actual time=29.604..55.104 rows=4162.50 loops=2)
                                 Hash Cond: (p.rental_id = r.rental_id)
                                 Buffers: shared hit=5653
                                 ->  Parallel Seq Scan on payment p  (cost=0.00..2647.47 rows=117647 width=10) (actual time=0.007..15.178 rows=200000.00 loops=1)
                                       Buffers: shared hit=1471
                                 ->  Parallel Hash  (cost=4824.55..4824.55 rows=3265 width=28) (actual time=29.521..29.528 rows=4162.50 loops=2)
                                       Buckets: 8192  Batches: 1  Memory Usage: 608kB
                                       Buffers: shared hit=4182
                                       ->  Hash Join  (cost=1304.26..4824.55 rows=3265 width=28) (actual time=11.595..55.595 rows=8325.00 loops=1)
                                             Hash Cond: (r.inventory_id = i.inventory_id)
                                             Buffers: shared hit=4182
                                             ->  Parallel Seq Scan on rental r  (cost=0.00..3046.47 rows=117647 width=8) (actual time=0.009..14.582 rows=200000.00 loops=1)
                                                   Buffers: shared hit=1870
                                             ->  Hash  (cost=1290.39..1290.39 rows=1110 width=28) (actual time=11.533..11.543 rows=1665.00 loops=1)
                                                   Buckets: 2048  Batches: 1  Memory Usage: 121kB
                                                   Buffers: shared hit=2312
                                                   ->  Hash Join  (cost=474.29..1290.39 rows=1110 width=28) (actual time=4.016..11.093 rows=1665.00 loops=1)
                                                         Hash Cond: (i.film_id = f.film_id)
                                                         Buffers: shared hit=2312
                                                         ->  Seq Scan on inventory i  (cost=0.00..655.00 rows=40000 width=8) (actual time=0.034..2.717 rows=40000.00 loops=1)
                                                               Buffers: shared hit=255
                                                         ->  Hash  (cost=471.51..471.51 rows=222 width=32) (actual time=3.967..3.974 rows=333.00 loops=1)
                                                               Buckets: 1024  Batches: 1  Memory Usage: 30kB
                                                               Buffers: shared hit=2057
                                                               ->  Nested Loop  (cost=1.49..471.51 rows=222 width=32) (actual time=0.113..3.866 rows=333.00 loops=1)
                                                                     Buffers: shared hit=2057
                                                                     ->  Hash Join  (cost=1.21..201.29 rows=667 width=11) (actual time=0.067..2.010 rows=666.00 loops=1)
                                                                           Hash Cond: (fc.category_id = c.category_id)
                                                                           Buffers: shared hit=59
                                                                           ->  Seq Scan on film_category fc  (cost=0.00..164.66 rows=10666 width=8) (actual time=0.018..0.764 rows=10666.00 loops=1)
                                                                                 Buffers: shared hit=58
                                                                           ->  Hash  (cost=1.20..1.20 rows=1 width=11) (actual time=0.032..0.034 rows=1.00 loops=1)
                                                                                 Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                                                                 Buffers: shared hit=1
                                                                                 ->  Seq Scan on category c  (cost=0.00..1.20 rows=1 width=11) (actual time=0.022..0.025 rows=1.00 loops=1)
                                                                                       Filter: ((name)::text ~~ '%Family%'::text)
                                                                                       Rows Removed by Filter: 15
                                                                                       Buffers: shared hit=1
                                                                     ->  Index Scan using film_pkey on film f  (cost=0.28..0.41 rows=1 width=21) (actual time=0.002..0.002 rows=0.50 loops=666)
                                                                           Index Cond: (film_id = fc.film_id)
                                                                           Filter: ((length)::numeric > (InitPlan 1).col1)
                                                                           Rows Removed by Filter: 0
                                                                           Index Searches: 666
                                                                           Buffers: shared hit=1998
 Planning:
   Buffers: shared hit=97
 Planning Time: 6.119 ms
 Execution Time: 184.118 ms
(72 rows)


Time: 202.260 ms
```
### Kelemahan dan Solusi Singkat 

#### Kelemahan 1 -Sequential Scan pada tabel besar payment dan rental
Query melakukan `Parallel Seq Scan` terhadap seluruh tabel `payment` dan `rental`, masing-masing sebanyak sekitar 200.000 baris. Hal ini menambah biaya pemrosesan karena sebagian besar data dibaca terlebih dahulu sebelum dikurangi melalui proses join.

**Solusi Singkat** : Tambahkan index pada kolom yang digunakan untuk menghubungkan tabel, misalnya `payment(rental_id)` dan `rental(inventory_id)`. Dengan index yang sesuai, PostgreSQL memiliki alternatif untuk mengambil baris yang relevan tanpa selalu membaca seluruh tabel.

#### Kelemahan 2 - Filter film sudah sangat selektif, tetapi tabel `inventory` tetap dibaca seluruhnya

Setelah filter kategori `Family` dan `length > AVG(length)`, hanya terdapat sekitar **333 film** yang memenuhi kondisi. Namun, PostgreSQL masih melakukan `Seq Scan` terhadap seluruh **40.000 baris inventory** kemudian melakukan `Hash Join`.

**Solusi Singkat** : Tambahkan index pada `inventory(film_id)` agar pencarian inventory dapat dimulai dari kumpulan film yang sudah terfilter. Dengan demikian, PostgreSQL dapat memiliki opsi untuk mengambil inventory hanya dari film yang relevan sebelum bergabung dengan `rental` dan `payment`.

#### Kelemahan 3 — Pencarian kategori menggunakan `LIKE '%Family%'`
Kondisi `LIKE '%Family%'` menggunakan wildcard di awal string sehingga index B-Tree biasa pada `category.name` tidak dapat dimanfaatkan secara efektif. Selain itu, kebutuhan soal adalah mencari genre `Family` secara spesifik sehingga pencarian substring tidak diperlukan.

**Solusi Singkat:**   Ubah kondisi menjadi `C.name = 'Family'`. Equality comparison lebih sederhana dan memungkinkan penggunaan index pada `category.name` apabila diperlukan. Pada dataset ini dampaknya kecil karena tabel `category` hanya memiliki 16 baris, tetapi bentuk equality lebih sesuai dengan kebutuhan query.


# Soal 4 - Pharloom
## Query Perbaikan

```
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT r.rental_id) AS total_rentals,
    SUM(p.amount) AS total_payment,
    SUM(f.length) AS total_length
FROM customer c
JOIN rental r
    ON r.customer_id = c.customer_id
JOIN payment p
    ON p.rental_id = r.rental_id
JOIN inventory i
    ON r.inventory_id = i.inventory_id
JOIN film f
    ON i.film_id = f.film_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(DISTINCT r.rental_id) > 3
ORDER BY total_payment DESC;
```

Query tersebut menggantikan correlated subquery pada query Hornet dengan operasi `JOIN`, kemudian seluruh nilai agregasi dihitung dalam satu proses menggunakan `GROUP BY`. Kondisi pelanggan yang memiliki lebih dari tiga transaksi juga dipindahkan dari subquery pada `WHERE` menjadi `HAVING`.

---

## Hasil Query Perbaikan
```
praktikum2_querylab-# ORDER BY total_payment DESC;
 customer_id |    customer_name     | total_rentals | total_payment | total_length
-------------+----------------------+---------------+---------------+--------------
           5 | Annie Customer00005  |           325 |       2393.55 |        42564
        5343 | Martin Customer05343 |             8 |         75.84 |          988
        4943 | Cathy Customer04943  |             8 |         75.84 |         1110
       14143 | Yani Customer14143   |             8 |         75.84 |         1049
         543 | Wendy Customer00543  |             8 |         75.84 |         1068
       11543 | Yani Customer11543   |             8 |         75.84 |         1068
       21143 | Evan Customer21143   |             8 |         75.84 |         1049
       22943 | Kevin Customer22943  |             8 |         75.84 |         1110
       16343 | Oscar Customer16343  |             8 |         75.84 |          988
        7543 | Cathy Customer07543  |             8 |         75.84 |         1068
        9743 | Samuel Customer09743 |             8 |         75.84 |         1148
       16743 | Yani Customer16743   |             8 |         75.84 |         1148
         143 | Martin Customer00143 |             8 |         75.84 |         1049
       18543 | Evan Customer18543   |             8 |         75.84 |         1068
       20743 | Umar Customer20743   |             8 |         75.84 |         1148
        7143 | Samuel Customer07143 |             8 |         75.84 |         1049
       11943 | Ian Customer11943    |             8 |         75.84 |         1110
       23343 | Umar Customer23343   |             8 |         75.84 |          988
       18943 | Oscar Customer18943  |             8 |         75.84 |         1110
        2743 | Martin Customer02743 |             8 |         75.84 |         1148
        9343 | Ian Customer09343    |             8 |         75.84 |          988
        3143 | Wendy Customer03143  |             8 |         75.84 |         1049
        
....
```

---

## SS Pemrosesan Query Hornet — `EXPLAIN`

```
praktikum2_querylab=# EXPLAIN SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name, (SELECT COUNT(*) FROM rental r WHERE r.customer_id = c.customer_id) AS total_rentals, (SELECT SUM(p.amount) FROM payment p WHERE p.customer_id = c.customer_id) AS total_payment, (SELECT SUM(f.length) FROM film f JOIN inventory i ON f.film_id = i.film_id JOIN rental r ON i.inventory_id = r.inventory_id WHERE r.customer_id = c.customer_id) AS total_length FROM customer c WHERE (SELECT COUNT(*) FROM rental r WHERE r.customer_id = c.customer_id) > 3 ORDER BY total_payment DESC;
                                                    QUERY PLAN
------------------------------------------------------------------------------------------------------------------
 Sort  (cost=215749132.38..215749153.21 rows=8333 width=84)
   Sort Key: ((SubPlan 2)) DESC
   ->  Seq Scan on customer c  (cost=0.00..215748589.71 rows=8333 width=84)
         Filter: ((SubPlan 4) > 3)
         SubPlan 1
           ->  Aggregate  (cost=4370.02..4370.03 rows=1 width=8)
                 ->  Seq Scan on rental r  (cost=0.00..4370.00 rows=8 width=0)
                       Filter: (customer_id = c.customer_id)
         SubPlan 2
           ->  Aggregate  (cost=3971.02..3971.03 rows=1 width=32)
                 ->  Seq Scan on payment p  (cost=0.00..3971.00 rows=8 width=6)
                       Filter: (customer_id = c.customer_id)
         SubPlan 3
           ->  Aggregate  (cost=4439.09..4439.10 rows=1 width=8)
                 ->  Nested Loop  (cost=0.57..4439.07 rows=8 width=4)
                       ->  Nested Loop  (cost=0.29..4436.46 rows=8 width=4)
                             ->  Seq Scan on rental r_1  (cost=0.00..4370.00 rows=8 width=4)
                                   Filter: (customer_id = c.customer_id)
                             ->  Index Scan using inventory_pkey on inventory i  (cost=0.29..8.31 rows=1 width=8)
                                   Index Cond: (inventory_id = r_1.inventory_id)
                       ->  Index Scan using film_pkey on film f  (cost=0.28..0.33 rows=1 width=8)
                             Index Cond: (film_id = i.film_id)
         SubPlan 4
           ->  Aggregate  (cost=4370.02..4370.03 rows=1 width=8)
                 ->  Seq Scan on rental r_2  (cost=0.00..4370.00 rows=8 width=0)
                       Filter: (customer_id = c.customer_id)
(26 rows)


Time: 2.816 ms
```
---

## SS Pemrosesan Query Perbaikan — `EXPLAIN`

```
praktikum2_querylab=# EXPLAIN
praktikum2_querylab-# SELECT
praktikum2_querylab-#     c.customer_id,
praktikum2_querylab-#     c.first_name || ' ' || c.last_name AS customer_name,
praktikum2_querylab-#     COUNT(DISTINCT r.rental_id) AS total_rentals,
praktikum2_querylab-#     SUM(p.amount) AS total_payment,
praktikum2_querylab-#     SUM(f.length) AS total_length
praktikum2_querylab-# FROM customer c
praktikum2_querylab-# JOIN rental r
praktikum2_querylab-#     ON r.customer_id = c.customer_id
praktikum2_querylab-# JOIN payment p
praktikum2_querylab-#     ON p.rental_id = r.rental_id
praktikum2_querylab-# JOIN inventory i
praktikum2_querylab-#     ON r.inventory_id = i.inventory_id
praktikum2_querylab-# JOIN film f
praktikum2_querylab-#     ON i.film_id = f.film_id
praktikum2_querylab-# GROUP BY
praktikum2_querylab-#     c.customer_id,
praktikum2_querylab-#     c.first_name,
praktikum2_querylab-#     c.last_name
praktikum2_querylab-# HAVING COUNT(DISTINCT r.rental_id) > 3
praktikum2_querylab-# ORDER BY total_payment DESC;
                                                   QUERY PLAN
-----------------------------------------------------------------------------------------------------------------
 Sort  (cost=44887.41..44908.24 rows=8333 width=103)
   Sort Key: (sum(p.amount)) DESC
   ->  GroupAggregate  (cost=41428.07..44344.74 rows=8333 width=103)
         Group Key: c.customer_id
         Filter: (count(DISTINCT r.rental_id) > 3)
         ->  Sort  (cost=41428.07..41928.07 rows=200000 width=37)
               Sort Key: c.customer_id, r.rental_id
               ->  Hash Join  (cost=9845.50..18347.93 rows=200000 width=37)
                     Hash Cond: (i.film_id = f.film_id)
                     ->  Hash Join  (cost=9422.50..17399.66 rows=200000 width=37)
                           Hash Cond: (r.inventory_id = i.inventory_id)
                           ->  Hash Join  (cost=8267.50..15719.60 rows=200000 width=37)
                                 Hash Cond: (r.customer_id = c.customer_id)
                                 ->  Hash Join  (cost=7347.00..14274.01 rows=200000 width=18)
                                       Hash Cond: (p.rental_id = r.rental_id)
                                       ->  Seq Scan on payment p  (cost=0.00..3471.00 rows=200000 width=10)
                                       ->  Hash  (cost=3870.00..3870.00 rows=200000 width=12)
                                             ->  Seq Scan on rental r  (cost=0.00..3870.00 rows=200000 width=12)
                                 ->  Hash  (cost=608.00..608.00 rows=25000 width=23)
                                       ->  Seq Scan on customer c  (cost=0.00..608.00 rows=25000 width=23)
                           ->  Hash  (cost=655.00..655.00 rows=40000 width=8)
                                 ->  Seq Scan on inventory i  (cost=0.00..655.00 rows=40000 width=8)
                     ->  Hash  (cost=323.00..323.00 rows=8000 width=8)
                           ->  Seq Scan on film f  (cost=0.00..323.00 rows=8000 width=8)
(24 rows)


Time: 3.141 ms
```

Query plan perbaikan seharusnya tidak lagi memiliki beberapa correlated `SubPlan`. PostgreSQL dapat menggabungkan data melalui operasi join terlebih dahulu kemudian melakukan agregasi terhadap setiap customer menggunakan `GROUP BY`.

---

## Penjelasan dan Justifikasi

Query Hornet tidak efisien karena menggunakan beberapa correlated subquery yang bergantung pada `customer_id` dari baris customer yang sedang diproses. Akibatnya, operasi seperti menghitung jumlah rental, total pembayaran, dan total durasi film dapat dijalankan kembali berkali-kali untuk setiap customer. Pada jumlah data yang besar, pola ini menimbulkan banyak pengulangan scan dan meningkatkan waktu pemrosesan secara signifikan.

Query perbaikan mengganti correlated subquery tersebut dengan operasi `JOIN` antara tabel `customer`, `rental`, `payment`, `inventory`, dan `film`. Data kemudian dikelompokkan menggunakan `GROUP BY`, sehingga PostgreSQL dapat menghitung `COUNT` dan `SUM` dalam satu proses agregasi. Kondisi pelanggan dengan jumlah rental lebih dari tiga juga dapat ditentukan langsung menggunakan `HAVING`.

Dengan demikian, query perbaikan memiliki struktur pemrosesan yang lebih sederhana karena mengurangi eksekusi query berulang untuk setiap customer. Hal ini membuat optimizer memiliki lebih banyak kebebasan untuk memilih strategi seperti `Hash Join`, `Merge Join`, atau `Nested Loop`, serta melakukan agregasi setelah proses join, sehingga waktu pemrosesannya secara umum menjadi lebih cepat dibandingkan query Hornet.