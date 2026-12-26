# Latihan Query Processing — Merge Join

# Soal

Diketahui relasi dalam sebuah sistem perpustakaan sebagai berikut.

$$
\textbf{Anggota}=(\underline{aid},nama,kota)
$$

$$
\textbf{Peminjaman}=(\underline{pid},aid,bid,tanggal)
$$

Foreign key:

$$
Peminjaman.aid \rightarrow Anggota.aid
$$

Diasumsikan:

- Relasi **Anggota** terdiri atas 12.000 tuple yang tersimpan dalam 1.200 blok.
- Relasi **Peminjaman** terdiri atas 40.000 tuple yang tersimpan dalam 2.000 blok.
- Terdapat 12 kota berbeda pada atribut `kota`.
- Distribusi `kota` diasumsikan uniform.
- Data Peminjaman diasumsikan tersebar uniform terhadap Anggota.
- Relasi Anggota tersimpan secara fisik dalam urutan menaik berdasarkan `aid`.
- Relasi Peminjaman **belum terurut** berdasarkan `aid`.
- Selection terhadap Anggota dilakukan dengan linear scan.
- Hasil selection Anggota tetap mempertahankan urutan berdasarkan `aid`.
- Sistem menyediakan:

$$
M=52
$$

blok memory untuk external merge sort.

- Gunakan:

$$
b_b=1
$$

blok buffer per run pada proses merge external sort.

- Cost external merge sort:

$$
Cost_{sort}
=
b_r
\left(
2
\left\lceil
\log_{\left\lfloor M/b_b \right\rfloor-1}
\left(
\frac{b_r}{M}
\right)
\right\rceil
+
1
\right)
$$

- Jika kedua input sudah sorted pada atribut join, cost merge join adalah:

$$
Cost_{merge}=b_r+b_s
$$

- Cost dihitung hanya dalam jumlah **block transfer**.
- Projection akhir dilakukan dengan pipeline.
- Join dilakukan berdasarkan:

$$
Anggota.aid=Peminjaman.aid
$$

Diketahui query:

$$
\Pi_{nama,pid}
\left(
\sigma_{kota='Bandung'}(Anggota)
\bowtie
Peminjaman
\right)
$$

Tentukan:

1. Cost dan jumlah tuple hasil selection Anggota Bandung.
2. Jumlah blok hasil selection tersebut.
3. Cost untuk mengurutkan Peminjaman berdasarkan `aid`.
4. Cost merge join.
5. Jumlah tuple hasil join.
6. Cost projection.
7. Total cost seluruh evaluation plan.

---

# Jawaban

Definisikan:

$$
A=
\sigma_{kota='Bandung'}(Anggota)
$$

dan:

$$
B=
A\bowtie Peminjaman
$$

## 1. Selection Anggota Bandung

Tidak terdapat index yang digunakan pada `kota`, sehingga selection dilakukan dengan linear scan.

$$
Cost(A)=b_{Anggota}=1.200
$$

Karena terdapat 12 kota dengan distribusi uniform:

$$
n_A=\frac{12.000}{12}=1.000
$$

Jadi:

$$
\boxed{Cost(A)=1.200}
$$

$$
\boxed{n_A=1.000}
$$

## 2. Jumlah Blok A

Blocking factor Anggota:

$$
f_{Anggota}
=
\frac{12.000}{1.200}
=
10
$$

tuple per blok.

Maka:

$$
b_A
=
\left\lceil
\frac{1.000}{10}
\right\rceil
=
100
$$

$$
\boxed{b_A=100}
$$

Karena Anggota sejak awal tersimpan berdasarkan `aid` dan selection dilakukan dengan scan berurutan, hasil A tetap terurut berdasarkan `aid`.

Jadi A tidak perlu di-sort lagi.

## 3. Sorting Peminjaman

Peminjaman belum terurut berdasarkan `aid`, sehingga harus dilakukan external merge sort.

Diketahui:

$$
b_{Peminjaman}=2.000
$$

$$
M=52
$$

$$
b_b=1
$$

Basis log:

$$
\left\lfloor
\frac{M}{b_b}
\right\rfloor-1
=
52-1
=
51
$$

Jumlah merge pass:

$$
\left\lceil
\log_{51}
\left(
\frac{2.000}{52}
\right)
\right\rceil
$$

$$
=
\left\lceil
\log_{51}(38{,}46)
\right\rceil
=
1
$$

Cost sorting:

$$
Cost_{sort}
=
2.000(2(1)+1)
$$

$$
=
2.000\times3
=
6.000
$$

$$
\boxed{Cost_{sort}=6.000}
$$

## 4. Merge Join

Sekarang kedua input telah terurut berdasarkan `aid`.

Cost merge join:

$$
Cost(B)
=
b_A+b_{Peminjaman}
$$

$$
=
100+2.000
$$

$$
\boxed{Cost(B)=2.100}
$$

## 5. Jumlah Tuple Hasil Join

Karena:

$$
Peminjaman.aid\rightarrow Anggota.aid
$$

dan Peminjaman tersebar uniform terhadap Anggota, proporsi Peminjaman milik Anggota Bandung adalah:

$$
\frac{1}{12}
$$

Maka:

$$
n_B
=
40.000\times\frac{1}{12}
$$

$$
=
3.333{,}33
$$

Sebagai estimasi:

$$
\boxed{n_B\approx3.333}
$$

tuple.

## 6. Projection

Projection:

$$
\Pi_{nama,pid}(B)
$$

dilakukan dengan pipeline.

Maka:

$$
\boxed{Cost_{projection}=0}
$$

Estimasi tuple akhir:

$$
\boxed{n_{final}\approx3.333}
$$

## 7. Total Cost

$$
Total
=
1.200+6.000+2.100+0
$$

$$
\boxed{Total=9.300\text{ block transfers}}
$$

# Ringkasan

| Operasi | Algoritma | Cost | Banyak Tuple |
|---|---|---:|---:|
| Selection Anggota Bandung → A | Linear scan | 1.200 | 1.000 |
| Sort Peminjaman berdasarkan `aid` | External merge sort | 6.000 | 40.000 |
| A ⋈ Peminjaman → B | Merge join | 2.100 | ≈ 3.333 |
| Projection | Pipeline | 0 | ≈ 3.333 |
| **Total** |  | **9.300** | **≈ 3.333** |

Catatan: merge join dapat digunakan karena join merupakan equi-join dan kedua input telah terurut berdasarkan atribut join. Jika kedua relasi sejak awal sudah terurut berdasarkan `aid`, maka cost sorting menjadi 0 dan total cost turun menjadi 3.300 block transfer.
