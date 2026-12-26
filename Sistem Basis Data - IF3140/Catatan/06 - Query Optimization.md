# Catatan Query Optimization

## 1. Gambaran Umum

Query optimization adalah proses memilih query evaluation plan dengan estimasi cost paling rendah.

Satu query SQL bisa memiliki banyak cara eksekusi yang ekuivalen secara logika, tetapi cost-nya bisa sangat berbeda.

Contoh:

```sql
SELECT name, title
FROM instructor
JOIN teaches ON instructor.ID = teaches.ID
JOIN course ON teaches.course_id = course.course_id
WHERE instructor.dept_name = 'Music';
```

Query tersebut bisa dijalankan dengan beberapa plan:

1. Join semua tabel dulu, lalu filter `dept_name = 'Music'`.
2. Filter instructor dulu, baru join.
3. Join `teaches` dan `course` dulu, baru join dengan instructor.
4. Gunakan index pada `dept_name`, `ID`, atau `course_id`.

Plan kedua biasanya lebih baik karena selection dilakukan lebih awal sehingga intermediate result lebih kecil.

## 2. Tujuan Query Optimization

Tujuan optimizer:

```text
Memilih plan dengan estimated cost paling rendah.
```

Cost dihitung berdasarkan:

1. Statistik relation
2. Statistik intermediate result
3. Cost formula dari algoritma fisik
4. Ketersediaan index
5. Ukuran memory buffer

Langkah cost-based optimization:

1. Generate ekspresi relational algebra yang ekuivalen.
2. Beri anotasi algoritma fisik untuk setiap operasi.
3. Hitung estimasi cost setiap plan.
4. Pilih plan termurah.

## 3. Equivalent Expression

Dua ekspresi relational algebra disebut ekuivalen jika menghasilkan tuple yang sama untuk semua database instance yang valid.

Contoh:

```text
σ salary < 75000 (π salary (instructor))
```

ekuivalen dengan:

```text
π salary (σ salary < 75000 (instructor))
```

Keduanya menghasilkan salary instructor yang kurang dari 75000, tetapi plan kedua bisa lebih efisien karena selection dilakukan lebih awal.

## 4. Equivalence Rules Penting

### 4.1 Selection Bisa Dipecah

```text
σ θ1 AND θ2 (E) = σ θ1 (σ θ2 (E))
```

Artinya kondisi selection yang kompleks bisa dipecah menjadi beberapa selection sederhana.

Manfaat:

1. Kondisi yang paling selektif bisa dilakukan lebih awal.
2. Jika salah satu kondisi punya index, index bisa digunakan.

### 4.2 Selection Bersifat Commutative

```text
σ θ1 (σ θ2 (E)) = σ θ2 (σ θ1 (E))
```

Urutan selection dapat ditukar.

Prinsip praktis:

```text
Kerjakan selection yang paling mengurangi data terlebih dahulu.
```

### 4.3 Projection Berturut-turut Bisa Disederhanakan

```text
π L1 (π L2 (...(π Ln(E)))) = π L1(E)
```

Selama atribut yang dibutuhkan tetap tersedia, projection yang tidak perlu dapat dihilangkan.

### 4.4 Selection dan Cartesian Product Bisa Menjadi Join

```text
σ θ (E1 × E2) = E1 ⋈θ E2
```

Ini penting karena join biasanya lebih efisien daripada membuat Cartesian product lalu filter.

Cartesian product dapat menghasilkan intermediate result yang sangat besar.

### 4.5 Join Bersifat Commutative

```text
E1 ⋈ E2 = E2 ⋈ E1
```

Urutan kiri-kanan join dapat ditukar.

Manfaat:

1. Optimizer bisa memilih relation kecil sebagai outer.
2. Optimizer bisa memilih relation yang punya index sebagai inner.

### 4.6 Join Bersifat Associative

```text
(E1 ⋈ E2) ⋈ E3 = E1 ⋈ (E2 ⋈ E3)
```

Artinya urutan join dapat diubah.

Ini sangat penting karena join order sangat memengaruhi ukuran intermediate result.

Contoh:

Jika `E1 ⋈ E2` kecil, tetapi `E2 ⋈ E3` besar, maka lebih baik:

```text
(E1 ⋈ E2) ⋈ E3
```

### 4.7 Selection Bisa Didorong ke Bawah Join

Jika kondisi selection hanya melibatkan atribut dari `E1`:

```text
σ θ0 (E1 ⋈ E2) = (σ θ0 (E1)) ⋈ E2
```

Prinsip:

```text
Filter data sedini mungkin.
```

Ini disebut pushing selections.

### 4.8 Projection Bisa Didorong ke Bawah Join

Projection dapat dilakukan lebih awal selama atribut yang dibutuhkan untuk join tetap disimpan.

Prinsip:

```text
Buang kolom yang tidak dibutuhkan sedini mungkin.
```

Ini disebut pushing projections.

Manfaat:

1. Ukuran tuple intermediate lebih kecil.
2. Jumlah block yang dibutuhkan lebih sedikit.
3. Join berikutnya lebih murah.

## 5. Heuristik Optimasi

Heuristik adalah aturan praktis untuk memilih plan yang biasanya bagus.

| Heuristik | Alasan |
|---|---|
| Push selection early | Mengurangi jumlah tuple lebih awal |
| Push projection early | Mengurangi ukuran tuple lebih awal |
| Hindari Cartesian product | Intermediate result bisa sangat besar |
| Join relation yang menghasilkan hasil kecil lebih dulu | Cost join berikutnya lebih rendah |
| Gunakan index jika selektif | Mengurangi block yang dibaca |
| Jangan pakai index jika hasil sangat besar | Random I/O bisa lebih mahal dari full scan |
| Pilih algoritma join sesuai kondisi | Hash/merge/index nested-loop punya kondisi masing-masing |

## 6. Statistik untuk Cost Estimation

Optimizer membutuhkan statistik dari katalog database.

| Simbol | Arti |
|---|---|
| `nr` | jumlah tuple pada relation `r` |
| `br` | jumlah block relation `r` |
| `lr` | ukuran tuple relation `r` |
| `fr` | blocking factor, jumlah tuple per block |
| `V(A, r)` | jumlah distinct value atribut `A` pada relation `r` |

Hubungan `br`, `nr`, dan `fr`:

```text
br = nr / fr
```

Jika tidak bulat, biasanya dibulatkan ke atas.

## 7. Histogram

Histogram digunakan untuk memperkirakan distribusi nilai pada atribut.

Jenis umum:

1. Equi-width histogram
2. Equi-depth histogram

Fungsi histogram:

1. Membantu estimasi jumlah tuple hasil selection.
2. Lebih akurat daripada asumsi distribusi uniform.
3. Berguna untuk range query seperti `A <= v`.

## 8. Selection Size Estimation

### 8.1 Equality Selection

Untuk:

```text
σ A = v (r)
```

Estimasi jumlah tuple:

```text
nr / V(A, r)
```

Jika `A` adalah key:

```text
hasil = 1 tuple
```

### 8.2 Range Selection

Untuk:

```text
σ A <= v (r)
```

Jika diketahui `min(A,r)` dan `max(A,r)`:

```text
c = nr * (v - min(A,r)) / (max(A,r) - min(A,r))
```

Jika tidak ada statistik:

```text
c = nr / 2
```

### 8.3 Complex Selection: AND

Untuk:

```text
σ θ1 AND θ2 AND ... AND θn (r)
```

Jika masing-masing kondisi menghasilkan `s1`, `s2`, ..., `sn` tuple, maka dengan asumsi independence:

```text
nr * (s1 / nr) * (s2 / nr) * ... * (sn / nr)
```

Atau:

```text
(s1 * s2 * ... * sn) / nr^(n-1)
```

### 8.4 Complex Selection: OR

Untuk:

```text
σ θ1 OR θ2 OR ... OR θn (r)
```

Estimasi:

```text
nr * (1 - (1 - s1/nr)(1 - s2/nr)...(1 - sn/nr))
```

### 8.5 Negation

Untuk:

```text
σ NOT θ (r)
```

Estimasi:

```text
nr - size(σ θ (r))
```

## 9. Join Size Estimation

Join size estimation digunakan untuk memperkirakan ukuran hasil join.

### 9.1 Cartesian Product

Jika `r` dan `s` tidak punya atribut join yang sama:

```text
|r × s| = nr * ns
```

Cartesian product biasanya sangat mahal.

### 9.2 Join dengan Key

Jika atribut join adalah key pada `r`, maka setiap tuple `s` match dengan paling banyak satu tuple `r`.

Maka:

```text
|r ⋈ s| <= ns
```

Jika atribut join di `s` adalah foreign key yang mereferensi `r`, maka:

```text
|r ⋈ s| = ns
```

Contoh:

```text
student ⋈ takes
```

Jika `takes.ID` adalah foreign key ke `student.ID`, maka:

```text
|student ⋈ takes| = ntakes
```

### 9.3 Join Bukan Key

Jika join dilakukan pada atribut `A` dan `A` bukan key:

```text
nr * ns / V(A, s)
```

atau:

```text
nr * ns / V(A, r)
```

Ambil estimasi yang lebih kecil.

Bentuk praktis yang sering dipakai:

```text
nr * ns / max(V(A,r), V(A,s))
```

## 10. Contoh Join Size dari Materi

Diketahui:

```text
nstudent = 5000
ntakes = 10000
V(ID, takes) = 2500
V(ID, student) = 5000
```

Estimasi pertama:

```text
5000 * 10000 / 2500 = 20000
```

Estimasi kedua:

```text
5000 * 10000 / 5000 = 10000
```

Ambil yang lebih kecil:

```text
10000 tuple
```

Jika diketahui `takes.ID` foreign key ke `student.ID`, maka langsung:

```text
|student ⋈ takes| = ntakes = 10000
```

## 11. Estimasi Distinct Value

Distinct value penting karena dipakai untuk menghitung selection dan join berikutnya.

Untuk selection:

Jika kondisi memaksa atribut `A` bernilai satu nilai tertentu:

```text
V(A, σθ(r)) = 1
```

Jika kondisi memaksa `A` mengambil beberapa nilai tertentu:

```text
V(A, σθ(r)) = jumlah nilai yang mungkin
```

Jika selection punya selectivity `s`:

```text
V(A, σθ(r)) = V(A,r) * s
```

Untuk kasus umum:

```text
min(V(A,r), jumlah tuple hasil selection)
```

Untuk join:

Jika semua atribut `A` berasal dari `r`:

```text
V(A, r ⋈ s) = min(V(A,r), jumlah tuple hasil join)
```

## 12. Cost-Based Optimization

Cost-based optimization mencoba banyak plan dan memilih yang cost-nya paling rendah.

Masalahnya, jumlah join order bisa sangat besar.

Untuk query:

```text
r1 ⋈ r2 ⋈ ... ⋈ rn
```

jumlah kemungkinan join order bisa meledak secara eksponensial.

Karena itu digunakan dynamic programming.

## 13. Dynamic Programming untuk Join Order

Ide dynamic programming:

```text
bestplan[S] = plan termurah untuk subset relation S
```

Langkah:

1. Hitung plan terbaik untuk setiap relation tunggal.
2. Hitung plan terbaik untuk setiap pasangan relation.
3. Hitung plan terbaik untuk setiap tiga relation.
4. Lanjut sampai seluruh relation.
5. Simpan hasil agar tidak dihitung ulang.

Pseudo-ide:

```text
findbestplan(S):
    jika bestplan[S] sudah ada:
        return bestplan[S]

    jika S hanya berisi satu relation:
        pilih access plan terbaik
    selain itu:
        coba semua pembagian S menjadi S1 dan S-S1
        hitung cost join
        simpan plan termurah
```

Manfaat:

1. Tidak perlu menghitung ulang subset yang sama.
2. Mengurangi jumlah plan yang harus dievaluasi.
3. Tetap bisa memilih plan berdasarkan cost.

## 14. Left-Deep Join Tree

Left-deep join tree adalah join tree yang sisi kanan setiap join selalu relation dasar, bukan hasil intermediate join.

Contoh left-deep:

```text
(((r1 ⋈ r2) ⋈ r3) ⋈ r4)
```

Contoh non-left-deep:

```text
(r1 ⋈ r2) ⋈ (r3 ⋈ r4)
```

Banyak optimizer mempertimbangkan left-deep tree karena:

1. Search space lebih kecil.
2. Lebih mudah menggunakan pipelining.
3. Cocok untuk indexed nested-loop join.

Kompleksitas mencari best left-deep join tree:

```text
O(n * 2^n)
```

Sedangkan bushy tree dengan dynamic programming:

```text
O(3^n)
```

## 15. Mengapa Cheapest Operator Tidak Selalu Best Plan?

Optimizer tidak cukup hanya memilih algoritma termurah untuk setiap operasi secara lokal.

Contoh:

1. Hash join mungkin lebih murah daripada merge join.
2. Tetapi merge join menghasilkan output sorted.
3. Jika operasi berikutnya membutuhkan sorted input, merge join bisa membuat total plan lebih murah.

Jadi yang dipilih adalah:

```text
plan dengan total cost paling rendah
```

bukan:

```text
operator individual yang paling murah
```

## 16. Contoh Optimasi: Push Selection

Query:

```sql
SELECT name, title
FROM instructor
JOIN teaches ON instructor.ID = teaches.ID
JOIN course ON teaches.course_id = course.course_id
WHERE instructor.dept_name = 'Music';
```

Plan kurang baik:

```text
σ dept_name='Music' ((instructor ⋈ teaches) ⋈ course)
```

Plan lebih baik:

```text
(σ dept_name='Music' (instructor) ⋈ teaches) ⋈ course
```

Alasan:

1. Jumlah tuple instructor dikurangi lebih awal.
2. Join dengan teaches menjadi lebih kecil.
3. Intermediate result lebih kecil.
4. Total I/O lebih rendah.

## 17. Contoh Optimasi: Push Projection

Misalnya query hanya membutuhkan:

```text
name, title
```

Maka atribut seperti:

```text
salary, semester, year, credit
```

mungkin tidak perlu dibawa terus ke intermediate result.

Projection bisa dilakukan lebih awal, tetapi atribut join harus tetap disimpan.

Contoh:

```text
π name,title ((σ dept_name='Music'(instructor) ⋈ teaches) ⋈ π course_id,title(course))
```

dapat dioptimasi dengan membuang atribut yang tidak dibutuhkan, selama `ID` dan `course_id` tetap tersedia untuk join.

## 18. Cara Menjawab Soal Optimasi

Jika soal meminta memilih plan terbaik:

1. Ubah SQL ke relational algebra.
2. Push selection sedini mungkin.
3. Push projection sedini mungkin.
4. Estimasi ukuran hasil selection.
5. Estimasi ukuran hasil join.
6. Cek index yang tersedia.
7. Pilih algoritma fisik untuk selection/join.
8. Hitung cost.
9. Bandingkan plan.
10. Jelaskan alasan plan termurah.

## 19. Template Jawaban Kuis

Jika ditanya "mengapa plan A lebih baik dari plan B", gunakan pola:

```text
Plan A lebih baik karena selection/projection dilakukan lebih awal,
sehingga ukuran intermediate result lebih kecil. Akibatnya cost join
dan jumlah block transfer menurun. Selain itu, plan A dapat memanfaatkan
index/hash join/merge join sehingga estimated cost lebih rendah daripada
plan B.
```

Jika ditanya "apakah index selalu lebih baik":

```text
Tidak selalu. Index lebih baik jika kondisi selection selektif, yaitu hanya
menghasilkan sedikit tuple. Jika hasil selection besar, terutama pada secondary
index, akses ke record bisa menjadi random I/O yang mahal. Dalam kasus seperti
itu, full table scan bisa lebih murah.
```

Jika ditanya "mengapa join order penting":

```text
Join order penting karena hasil intermediate dari join dapat sangat berbeda.
Jika join pertama menghasilkan relation besar, join berikutnya menjadi mahal.
Optimizer berusaha memilih join order yang menghasilkan intermediate result
sekecil mungkin.
```

## 20. Ringkasan Cepat

1. Query optimization memilih plan dengan estimated cost paling kecil.
2. Relational algebra expression bisa ditransformasi menggunakan equivalence rules.
3. Selection dan projection sebaiknya didorong ke bawah.
4. Cartesian product harus dihindari jika bisa diganti join.
5. Join order sangat penting.
6. Statistik seperti `nr`, `br`, dan `V(A,r)` digunakan untuk estimasi cost.
7. Selection equality diperkirakan dengan `nr / V(A,r)`.
8. Join bukan key diperkirakan dengan `nr * ns / max(V(A,r), V(A,s))`.
9. Foreign key join menghasilkan ukuran sesuai sisi foreign key.
10. Dynamic programming digunakan untuk mencari join order terbaik tanpa mengecek semua kemungkinan secara brute force.

