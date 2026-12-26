# Latihan Query Optimization 1 — Mudah

## Soal

Diketahui relasi dalam skema b1asis data relasional sebuah sistem perpustakaan sebagai berikut.

$$
\textbf{Anggota}=(\underline{aid},nama,umur,kota)
$$

$$
\textbf{Buku}=(\underline{bid},judul,kategori)
$$

$$
\textbf{Peminjaman}=(aid,bid,tanggal)
$$

Foreign key:

$$
Peminjaman(aid)\rightarrow Anggota(aid)
$$

$$
Peminjaman(bid)\rightarrow Buku(bid)
$$

Diasumsikan:

- Anggota terdiri atas 20.000 tuple dalam 2.000 blok.
- Buku terdiri atas 40.000 tuple dalam 4.000 blok.
- Peminjaman terdiri atas 240.000 tuple dalam 12.000 blok.
- Terdapat 20 kota berbeda.
- Terdapat 200 kategori berbeda.
- Distribusi `kota` dan `kategori` uniform.
- Peminjaman tersebar uniform terhadap Anggota dan Buku.
- Tuple hasil Buku dengan Peminjaman berukuran 2 kali tuple Peminjaman.
- Terdapat secondary index `Buku.kategori` dengan kedalaman 2.
- Terdapat secondary index `Peminjaman.bid` dengan kedalaman 3.
- Evaluasi menggunakan pipeline kecuali jika perlu materialisasi.
- Cost dihitung dalam block transfer.

Diketahui query:

$$
\Pi_{nama}
\left(
\sigma_{kota='Bandung'}(Anggota)
\bowtie
\left(
\sigma_{kategori='Novel'}(Buku)
\bowtie Peminjaman
\right)
\right)
$$

1. Tuliskan evaluation plan yang memanfaatkan dua index tersebut dan estimasikan cost serta jumlah tuple hasil.
2. Tuliskan ekspresi aljabar relasional yang ekuivalen dengan menerapkan equivalence rules, kemudian buat evaluation plan baru dan estimasikan cost-nya.

---

## Jawaban

### 1. Evaluation Plan dengan Index

Definisikan:

$$
A=\sigma_{kategori='Novel'}(Buku)
$$

$$
B=A\bowtie Peminjaman
$$

$$
C=\sigma_{kota='Bandung'}(Anggota)
$$

$$
D=C\bowtie B
$$

#### Selection Buku Novel

$$
n_A=\frac{40.000}{200}=200
$$

Secondary index non-key:

$$
Cost(A)=2+200=202
$$

#### Join A dengan Peminjaman

Rata-rata Peminjaman per buku:

$$
\frac{240.000}{40.000}=6
$$

Cost satu lookup `Peminjaman.bid`:

$$
c=3+6=9
$$

Dengan A sebagai outer:

$$
Cost(B)=200\times9=1.800
$$

$$
n_B=200\times6=1.200
$$

Blocking factor Peminjaman:

$$
f_{Peminjaman}=\frac{240.000}{12.000}=20
$$

Karena tuple B dua kali lebih besar:

$$
f_B=10
$$

$$
b_B=\frac{1.200}{10}=120
$$

Materialisasi B:

$$
Cost_{matB}=120
$$

#### Selection Anggota Bandung

Tidak terdapat index pada kota:

$$
Cost(C)=2.000
$$

$$
n_C=\frac{20.000}{20}=1.000
$$

#### Join C dengan B

Tuple nested-loop join:

$$
Cost(D)=1.000\times120=120.000
$$

Karena Bandung adalah $\frac1{20}$ dari Anggota:

$$
n_D=1.200\times\frac1{20}=60
$$

Projection:

$$
Cost=0
$$

Total:

$$
Total_1=
202+1.800+120+2.000+120.000
$$

$$
\boxed{Total_1=124.122}
$$

Jumlah tuple akhir:

$$
\boxed{60}
$$

### 2. Evaluation Plan Hasil Optimisasi

Selection tetap dilakukan sebelum join karena mengurangi ukuran input join:

$$
A=\sigma_{kategori='Novel'}(Buku)
$$

$$
C=\sigma_{kota='Bandung'}(Anggota)
$$

Dengan sifat komutatif dan asosiatif join, query dapat dievaluasi dengan physical plan yang lebih murah pada join terakhir.

Jumlah blok C:

$$
f_{Anggota}=\frac{20.000}{2.000}=10
$$

$$
b_C=\frac{1.000}{10}=100
$$

Diketahui:

$$
b_B=120
$$

Gunakan block nested-loop join dengan C sebagai outer:

$$
Cost(D_{opt})=b_C\times b_B+b_C
$$

$$
Cost(D_{opt})=100\times120+100=12.100
$$

Operasi lain tetap:

$$
Cost(A)=202
$$

$$
Cost(B)=1.800
$$

$$
Cost_{matB}=120
$$

$$
Cost(C)=2.000
$$

Maka:

$$
Total_{opt}
=
202+1.800+120+2.000+12.100
$$

$$
\boxed{Total_{opt}=16.222}
$$

Jumlah tuple akhir tetap:

$$
\boxed{60}
$$

| Plan | Total Cost | Tuple Akhir |
|---|---:|---:|
| Plan awal | 124.122 | 60 |
| Plan hasil optimisasi | 16.222 | 60 |

Optimisasi tidak mengubah hasil query; optimisasi mengubah cara evaluasi agar estimated cost lebih kecil.
