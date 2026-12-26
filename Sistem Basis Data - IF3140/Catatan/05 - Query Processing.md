# Catatan Query Processing

## 1. Gambaran Umum

Query processing adalah proses bagaimana DBMS menjalankan sebuah query SQL sampai menghasilkan jawaban. Secara umum tahapnya:

1. Parsing and translation
2. Optimization
3. Evaluation

Pada tahap parsing, query SQL diperiksa sintaksnya, nama tabel dan atribut dicek, lalu query diterjemahkan ke bentuk internal seperti relational algebra.

Pada tahap optimization, DBMS memilih rencana eksekusi yang paling murah dari banyak kemungkinan plan.

Pada tahap evaluation, query execution engine menjalankan plan yang sudah dipilih.

Contoh:

```sql
SELECT name
FROM instructor
WHERE salary < 75000;
```

Query tersebut bisa dijalankan dengan beberapa cara:

1. Scan seluruh tabel `instructor`.
2. Gunakan index pada `salary` jika tersedia.
3. Filter dulu tuple yang salary-nya sesuai, lalu ambil atribut `name`.

Plan yang dipilih bergantung pada estimasi cost.

## 2. Ukuran Cost Query

Cost biasanya diukur berdasarkan waktu total untuk menjawab query. Faktor yang memengaruhi:

1. Disk access
2. CPU
3. Network communication
4. Memory buffer

Pada materi ini, fokus utamanya adalah disk I/O karena paling dominan dan lebih mudah dihitung.

Cost dasar:

```text
Cost = b * tT + S * tS
```

Keterangan:

| Simbol | Arti |
|---|---|
| `b` | jumlah block transfer |
| `S` | jumlah seek |
| `tT` | waktu transfer satu block |
| `tS` | waktu satu seek |

Biasanya CPU cost diabaikan untuk penyederhanaan. Biaya menulis output akhir ke disk juga sering tidak dihitung karena output bisa langsung dikirim ke operasi parent.

## 3. Notasi Penting

| Simbol | Arti |
|---|---|
| `r` | relation atau tabel |
| `br` | jumlah block yang berisi tuple relation `r` |
| `nr` | jumlah tuple pada relation `r` |
| `bs` | jumlah block pada relation `s` |
| `ns` | jumlah tuple pada relation `s` |
| `M` | jumlah block buffer di memory |
| `hi` | tinggi index |
| `bb` | jumlah buffer block per run pada external sort |

## 4. Selection Operation

Selection adalah operasi memilih tuple yang memenuhi kondisi tertentu.

Contoh relational algebra:

```text
σ salary < 75000 (instructor)
```

Contoh SQL:

```sql
SELECT *
FROM instructor
WHERE salary < 75000;
```

### 4.1 Linear Search

Linear search membaca setiap block dari relation dan mengecek semua tuple.

Cost:

```text
br block transfer + 1 seek
```

Jika selection dilakukan pada key attribute, pencarian bisa berhenti setelah tuple ditemukan. Rata-rata cost:

```text
br / 2 block transfer + 1 seek
```

Kelebihan linear scan:

1. Bisa digunakan untuk semua kondisi.
2. Tidak membutuhkan index.
3. Cocok jika hasil selection sangat besar.

Kekurangan:

1. Mahal untuk tabel besar.
2. Harus membaca banyak block.

### 4.2 Selection Menggunakan Index

Index scan bisa digunakan jika kondisi selection berada pada search key dari index.

| Algoritma | Kondisi | Cost |
|---|---|---|
| A2 | Primary index, equality on key | `(hi + 1) * (tT + tS)` |
| A3 | Primary index, equality on non-key | `hi * (tT + tS) + tS + b * tT` |
| A4 | Secondary index, equality on key | `(hi + 1) * (tT + tS)` |
| A4 | Secondary index, equality on non-key | `(hi + n) * (tT + tS)` |

Catatan penting:

1. Primary index biasanya lebih efisien karena data tersimpan berurutan berdasarkan search key.
2. Secondary index pada non-key bisa mahal karena tuple hasil bisa tersebar di block berbeda.
3. Jika banyak tuple memenuhi kondisi, full scan kadang lebih murah daripada secondary index.

### 4.3 Selection dengan Comparison

Untuk kondisi seperti:

```text
σ A >= v (r)
σ A <= v (r)
```

Jika menggunakan primary index:

1. Untuk `A >= v`, gunakan index untuk mencari tuple pertama yang memenuhi, lalu scan berurutan.
2. Untuk `A <= v`, kadang cukup scan dari awal sampai nilai melebihi `v`.

Jika menggunakan secondary index:

1. Scan leaf index yang relevan.
2. Ambil pointer record.
3. Fetch record dari file.

Masalahnya, fetch record bisa random I/O, sehingga mahal jika hasilnya banyak.

## 5. Complex Selection

Untuk selection dengan banyak kondisi:

```text
σ θ1 AND θ2 AND ... AND θn (r)
```

Strategi:

1. Gunakan satu index yang paling selektif.
2. Setelah tuple diambil ke memory, cek kondisi lainnya.
3. Jika ada composite index, gunakan composite index.
4. Jika beberapa index tersedia, bisa ambil intersection dari record pointer.

Untuk kondisi OR:

```text
σ θ1 OR θ2 OR ... OR θn (r)
```

Strategi:

1. Gunakan index untuk masing-masing kondisi jika tersedia.
2. Ambil union dari record pointer.
3. Fetch record hasil union.

Jika tidak semua kondisi punya index, full scan bisa lebih masuk akal.

## 6. Sorting

Sorting diperlukan untuk:

1. `ORDER BY`
2. `GROUP BY`
3. Duplicate elimination
4. Sort-merge join

Jika data tidak muat di memory, digunakan external sort-merge.

Tahap external sort-merge:

1. Run generation
   - Baca `M` block ke memory.
   - Sort di memory.
   - Tulis sebagai sorted run.

2. Merge runs
   - Gabungkan beberapa run sampai menjadi satu hasil sorted.

Jumlah merge pass:

```text
ceil(log_{floor(M / bb) - 1}(br / M))
```

Block transfer external sort:

```text
br * (2 * jumlah_merge_pass + 1)
```

Intuisi:

1. Setiap pass biasanya membaca dan menulis data.
2. Final write sering tidak dihitung karena output bisa langsung dipakai operasi berikutnya.

## 7. Join Operation

Join adalah operasi yang biasanya paling mahal dalam query processing.

Contoh:

```sql
SELECT *
FROM student
JOIN takes ON student.ID = takes.ID;
```

Beberapa algoritma join:

1. Nested-loop join
2. Block nested-loop join
3. Indexed nested-loop join
4. Merge join
5. Hash join

## 8. Nested-Loop Join

Ide:

Untuk setiap tuple di relation outer, scan seluruh tuple di relation inner.

Cost worst-case:

```text
nr * bs + br block transfer
nr + br seek
```

Jika relation kecil muat di memory, cost bisa turun menjadi:

```text
br + bs block transfer + 2 seek
```

Kelemahan:

1. Sangat mahal untuk relation besar.
2. Banyak membaca inner relation berulang kali.

## 9. Block Nested-Loop Join

Ide:

Daripada membaca per tuple, join dilakukan per block.

Cost worst-case:

```text
br * bs + br block transfer
2 * br seek
```

Jika menggunakan `M` block memory:

```text
ceil(br / (M - 2)) * bs + br block transfer
2 * ceil(br / (M - 2)) seek
```

`M - 2` digunakan karena:

1. `M - 2` block untuk outer relation.
2. 1 block untuk inner relation.
3. 1 block untuk output.

Strategi penting:

1. Jadikan relation yang lebih kecil sebagai outer.
2. Gunakan buffer sebanyak mungkin untuk outer.
3. Jika inner punya index, pertimbangkan indexed nested-loop join.

## 10. Indexed Nested-Loop Join

Indexed nested-loop join cocok jika:

1. Join adalah equi-join atau natural join.
2. Inner relation punya index pada join attribute.

Cost:

```text
br * (tT + tS) + nr * c
```

`c` adalah cost untuk melakukan index lookup dan mengambil matching tuple dari inner relation.

Intuisi:

1. Outer relation dibaca sekali.
2. Untuk setiap tuple outer, DBMS mencari pasangan di inner menggunakan index.

Indexed nested-loop join bagus jika:

1. Outer relation kecil.
2. Index pada inner relation tersedia.
3. Jumlah matching tuple per lookup tidak terlalu besar.

## 11. Merge Join

Merge join cocok untuk:

1. Equi-join
2. Natural join
3. Relation yang sudah sorted pada join attribute

Langkah:

1. Sort kedua relation berdasarkan join attribute jika belum sorted.
2. Merge kedua relation seperti proses merge pada merge sort.

Cost join-nya jika sudah sorted:

```text
br + bs block transfer
ceil(br / bb) + ceil(bs / bb) seek
```

Jika belum sorted, tambahkan cost sorting.

Kelebihan:

1. Efisien jika input sudah sorted.
2. Output juga sorted sehingga bisa membantu operasi berikutnya.

Kekurangan:

1. Perlu sorting jika input belum sorted.
2. Tidak cocok untuk non-equi join.

## 12. Hash Join

Hash join cocok untuk:

1. Equi-join
2. Natural join

Ide:

1. Partition kedua relation menggunakan hash function pada join attribute.
2. Tuple yang mungkin match akan masuk ke partition yang sama.
3. Join cukup dilakukan antar partition yang bersesuaian.

Relation yang digunakan untuk membuat hash table disebut build input. Relation yang digunakan untuk mencari pasangan disebut probe input.

Biasanya relation yang lebih kecil dipilih sebagai build input.

Cost jika tidak perlu recursive partitioning:

```text
3 * (br + bs) block transfer
```

Versi lebih lengkap dari slide:

```text
3(br + bs) + 4 * nh block transfer
2(ceil(br / bb) + ceil(bs / bb)) seek
```

Jika build input muat seluruhnya di memory:

```text
br + bs
```

Kelebihan:

1. Sangat baik untuk equi-join besar.
2. Tidak perlu data sorted.

Kekurangan:

1. Tidak bisa untuk non-equi join.
2. Bisa bermasalah jika data skewed.
3. Bisa terjadi overflow jika partition tidak muat memory.

## 13. Materialization dan Pipelining

### Materialization

Materialization berarti hasil intermediate ditulis ke disk sebelum digunakan operasi berikutnya.

Contoh:

```text
σ dept_name = "Comp. Sci." (instructor) ⋈ teaches
```

DBMS bisa:

1. Hitung hasil selection.
2. Simpan hasilnya ke disk.
3. Baca lagi untuk join.

Kelemahan:

1. Ada biaya write intermediate result.
2. Ada biaya read kembali intermediate result.

### Pipelining

Pipelining berarti tuple hasil dari satu operasi langsung diteruskan ke operasi parent tanpa ditulis dulu ke disk.

Kelebihan:

1. Mengurangi I/O.
2. Bisa mulai menghasilkan output lebih cepat.

Kekurangan:

1. Tidak semua operasi bisa dipipeline.
2. Sort dan hash join sering membutuhkan blocking phase.

## 14. Ringkasan Pilihan Algoritma

| Situasi | Algoritma yang biasanya cocok |
|---|---|
| Tidak ada index | Linear scan |
| Equality pada key dengan index | Index scan |
| Selection menghasilkan banyak tuple | Full scan bisa lebih murah |
| Join kecil dan inner punya index | Indexed nested-loop join |
| Join equi besar | Hash join |
| Input sudah sorted | Merge join |
| Butuh output sorted | Merge join bisa menguntungkan |
| Memory besar | Block nested-loop atau hash join makin efisien |

## 15. Pola Soal Kuis

Jika diminta menghitung cost:

1. Tulis statistik yang diberikan: `nr`, `br`, `ns`, `bs`, `M`, index.
2. Tentukan algoritma yang mungkin digunakan.
3. Hitung cost masing-masing algoritma.
4. Bandingkan block transfer dan seek.
5. Pilih cost paling kecil.

Jika diminta menjelaskan kenapa suatu plan lebih baik:

1. Apakah selection dilakukan lebih awal?
2. Apakah projection mengurangi ukuran tuple?
3. Apakah join menghasilkan intermediate result kecil?
4. Apakah index membantu?
5. Apakah sorting/hash/materialization menambah cost?

## 16. Contoh Singkat

Diketahui:

```text
student: nr = 5000, br = 100
takes: ns = 10000, bs = 400
```

Nested-loop join dengan `student` sebagai outer:

```text
nr * bs + br
= 5000 * 400 + 100
= 2,000,100 block transfer
```

Nested-loop join dengan `takes` sebagai outer:

```text
ns * br + bs
= 10000 * 100 + 400
= 1,000,400 block transfer
```

Block nested-loop join dengan `student` sebagai outer:

```text
br * bs + br
= 100 * 400 + 100
= 40,100 block transfer
```

Kesimpulan:

Block nested-loop jauh lebih murah daripada nested-loop biasa karena inner relation tidak discan untuk setiap tuple, tetapi untuk setiap block outer.

## 17. Hal yang Perlu Diingat

1. Disk I/O adalah cost utama.
2. Index tidak selalu lebih murah.
3. Secondary index bisa mahal jika hasilnya banyak.
4. Join biasanya operasi paling mahal.
5. Hash join bagus untuk equi-join besar.
6. Merge join bagus jika input sudah sorted atau output sorted dibutuhkan.
7. Pipelining mengurangi kebutuhan menulis intermediate result.
8. Materialization lebih sederhana, tetapi bisa menambah I/O.

