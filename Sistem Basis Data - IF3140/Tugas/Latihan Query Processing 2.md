# Latihan Query Processing 2 — Sistem E-Commerce

## Soal

Diketahui relasi:

$$
\textbf{Customer}=(\underline{cid},nama,kota)
$$

$$
\textbf{Product}=(\underline{pid},namaProduk,kategori,harga)
$$

$$
\textbf{Purchase}=(cid,pid,tanggal)
$$

Foreign key:

$$
Purchase.cid\rightarrow Customer.cid
$$

$$
Purchase.pid\rightarrow Product.pid
$$

Diasumsikan:

- Customer terdiri atas 20.000 tuple dalam 2.000 blok.
- Product terdiri atas 50.000 tuple dalam 5.000 blok.
- Purchase terdiri atas 400.000 tuple dalam 20.000 blok.
- Terdapat 500 kategori berbeda dengan distribusi uniform.
- Purchase tersebar uniform terhadap Customer dan Product.
- Terdapat primary B+ tree index pada `Customer.cid` dengan tinggi index 3.
- Tidak terdapat index pada `Product.kategori`.
- Tersedia memory $M=102$ blok.
- Satu blok hasil join $Product\bowtie Purchase$ diasumsikan dapat menampung 10 tuple.
- Cost dihitung dalam block transfer.

Diketahui query:

$$
\Pi_{nama,namaProduk}
\left(
\sigma_{cid=2500}(Customer)
\bowtie
\left(
\sigma_{kategori='Laptop'}(Product)
\bowtie Purchase
\right)
\right)
$$

Gunakan block nested-loop join untuk join Product hasil selection dengan Purchase, primary index untuk selection Customer, dan nested-loop join untuk join terakhir. Tentukan cost dan jumlah tuple hasil.

---

## Jawaban

Definisikan:

$$
A=\sigma_{kategori='Laptop'}(Product)
$$

$$
B=A\bowtie Purchase
$$

$$
C=\sigma_{cid=2500}(Customer)
$$

$$
D=C\bowtie B
$$

### 1. Selection Product

Tidak terdapat index pada `kategori`:

$$
Cost(A)=5.000
$$

$$
n_A=\frac{50.000}{500}=100
$$

Blocking factor Product:

$$
f_{Product}=\frac{50.000}{5.000}=10
$$

$$
b_A=\frac{100}{10}=10
$$

$$
\boxed{Cost(A)=5.000,\quad n_A=100,\quad b_A=10}
$$

### 2. Block Nested-Loop Join A dengan Purchase

$$
M-2=100
$$

$$
Cost(B)=
\left\lceil\frac{b_A}{M-2}\right\rceil
b_{Purchase}+b_A
$$

$$
Cost(B)=
\left\lceil\frac{10}{100}\right\rceil
20.000+10
$$

$$
\boxed{Cost(B)=20.010}
$$

Karena Laptop adalah $\frac1{500}$ dari Product:

$$
n_B=\frac{400.000}{500}=800
$$

Dengan 10 tuple per blok:

$$
b_B=\frac{800}{10}=80
$$

$$
\boxed{n_B=800,\quad b_B=80}
$$

### 3. Selection Customer

`cid` adalah primary key dan mempunyai primary index:

$$
Cost(C)=h_i+1=3+1=4
$$

$$
\boxed{n_C=1}
$$

### 4. Join C dengan B

$$
Cost(D)=n_C\times b_B
$$

$$
Cost(D)=1\times80=80
$$

Dengan 20.000 Customer dan distribusi Purchase uniform:

$$
n_D=\frac{800}{20.000}=0{,}04
$$

Nilai tersebut merupakan estimasi statistik; hasil aktual query tetap berupa jumlah tuple bulat.

Projection menggunakan pipeline:

$$
Cost=0
$$

### Total

$$
Total=5.000+20.010+4+80
$$

$$
\boxed{Total=25.094\text{ block transfers}}
$$

| Operasi | Algoritma | Cost | Banyak Tuple |
|---|---|---:|---:|
| A | Linear scan | 5.000 | 100 |
| B | Block nested-loop join | 20.010 | 800 |
| C | Primary index | 4 | 1 |
| D | Nested-loop join | 80 | 0,04 estimasi |
| Projection | Pipeline | 0 | 0,04 estimasi |
| **Total** |  | **25.094** | **0,04 estimasi** |

> Jika B diwajibkan dimaterialisasi sebelum menjadi inner relation, tambahkan $b_B=80$, sehingga total menjadi 25.174.
