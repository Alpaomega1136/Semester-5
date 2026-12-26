# Latihan Query Processing 4 — Tes Kemampuan

## Soal

Diketahui relasi:

$$
\textbf{Customer}=(\underline{cid},nama,kota,status)
$$

$$
\textbf{Product}=(\underline{pid},namaProduk,kategori,harga)
$$

$$
\textbf{Purchase}=(\underline{tid},cid,pid,total)
$$

Foreign key:

$$
Purchase.cid\rightarrow Customer.cid
$$

$$
Purchase.pid\rightarrow Product.pid
$$

Diasumsikan:

- Customer terdiri atas 48.000 tuple dalam 4.800 blok.
- Terdapat 4 nilai `status` dan 24 nilai `kota`.
- Distribusi `status` dan `kota` uniform serta independen.
- Terdapat secondary B+ tree index pada `Customer.status` dengan tinggi 3.
- Product terdiri atas 72.000 tuple dalam 7.200 blok.
- Terdapat 360 kategori Product dengan distribusi uniform.
- Tidak terdapat index pada `Product.kategori`.
- Purchase terdiri atas 960.000 tuple dalam 48.000 blok.
- Purchase tersebar uniform terhadap Customer dan Product.
- Terdapat clustered B+ tree index pada `Purchase.cid` dengan tinggi 3.
- Tidak terdapat index pada `Purchase.pid`.
- Tersedia $M=52$ blok buffer.
- Tuple hasil $Customer\bowtie Purchase$ berukuran 2 kali tuple Purchase.
- D harus dimaterialisasi sebelum join berikutnya.
- Cost dihitung dalam block transfer.

Diketahui query:

$$
\Pi_{nama,namaProduk,total}
\left(
\sigma_{kategori='Gaming'}(Product)
\bowtie
\left(
\sigma_{status='Gold'\land kota='Bandung'}(Customer)
\bowtie Purchase
\right)
\right)
$$

Gunakan linear scan untuk Product Gaming, secondary index pada status Customer, indexed nested-loop join untuk Customer dengan Purchase, kemudian block nested-loop join untuk join terakhir. Tentukan total cost dan jumlah tuple akhir.

---

## Jawaban

Definisikan:

$$
A=\sigma_{kategori='Gaming'}(Product)
$$

$$
G=\sigma_{status='Gold'}(Customer)
$$

$$
C=\sigma_{kota='Bandung'}(G)
$$

$$
D=C\bowtie Purchase
$$

$$
E=A\bowtie D
$$

### 1. Selection Product Gaming

$$
Cost(A)=7.200
$$

$$
n_A=\frac{72.000}{360}=200
$$

$$
f_{Product}=\frac{72.000}{7.200}=10
$$

$$
b_A=\frac{200}{10}=20
$$

$$
\boxed{Cost(A)=7.200,\quad n_A=200,\quad b_A=20}
$$

### 2. Customer Gold dan Bandung

$$
n_G=\frac{48.000}{4}=12.000
$$

$$
Cost(G)=3+12.000=12.003
$$

Bandung merupakan $\frac1{24}$ dari Customer Gold:

$$
n_C=12.000\times\frac1{24}=500
$$

Filter kota dilakukan di memory:

$$
Cost(C)=0
$$

Blocking factor Customer:

$$
f_{Customer}=\frac{48.000}{4.800}=10
$$

$$
b_C=\frac{500}{10}=50
$$

### 3. Indexed Nested-Loop Join C dengan Purchase

Rata-rata Purchase per Customer:

$$
\frac{960.000}{48.000}=20
$$

Blocking factor Purchase:

$$
f_{Purchase}=\frac{960.000}{48.000}=20
$$

$$
b_{match}=
\left\lceil\frac{20}{20}\right\rceil=1
$$

$$
c=3+1=4
$$

$$
Cost(D)=b_C+n_C\times c
$$

$$
Cost(D)=50+500\times4=2.050
$$

$$
n_D=500\times20=10.000
$$

Karena tuple D dua kali tuple Purchase:

$$
f_D=\frac{20}{2}=10
$$

$$
b_D=\frac{10.000}{10}=1.000
$$

Materialisasi:

$$
Cost_{matD}=1.000
$$

### 4. Block Nested-Loop Join A dengan D

$$
M-2=50
$$

$$
Cost(E)=
\left\lceil\frac{20}{50}\right\rceil
1.000+20
$$

$$
\boxed{Cost(E)=1.020}
$$

Gaming adalah $\frac1{360}$ dari Product:

$$
n_E=10.000\times\frac1{360}
=27{,}78
$$

Estimasi:

$$
\boxed{n_E\approx28}
$$

Projection menggunakan pipeline:

$$
Cost=0
$$

### Total

$$
Total=
7.200+12.003+2.050+1.000+1.020
$$

$$
\boxed{Total=23.273\text{ block transfers}}
$$

| Operasi | Algoritma | Cost | Banyak Tuple |
|---|---|---:|---:|
| Product Gaming → A | Linear scan | 7.200 | 200 |
| Customer Gold → G | Secondary index | 12.003 | 12.000 |
| Bandung → C | Filter in memory | 0 | 500 |
| C ⋈ Purchase → D | Indexed nested-loop join | 2.050 | 10.000 |
| Materialisasi D | Materialisasi | 1.000 | 10.000 |
| A ⋈ D → E | Block nested-loop join | 1.020 | ≈ 28 |
| Projection | Pipeline | 0 | ≈ 28 |
| **Total** |  | **23.273** | **≈ 28** |

### Jawaban Konseptual

1. Secondary index non-key dapat lebih mahal dari linear scan karena satu nilai dapat cocok dengan banyak tuple yang tersebar pada banyak blok.
2. Pada $b_C+n_C\times c$, $b_C$ adalah cost membaca outer relation sekali, sedangkan $n_C\times c$ adalah cost satu indexed lookup untuk setiap tuple outer.
3. Yang dikalikan dengan $c$ adalah $n_C$, bukan $b_C$, karena indexed nested-loop melakukan lookup per tuple outer.
4. $\left\lceil\frac{b_A}{M-2}\right\rceil$ adalah jumlah batch outer yang harus diproses.
5. Nested-loop melakukan full scan inner per tuple outer; block nested-loop melakukan full scan inner per blok/batch outer; indexed nested-loop menggunakan index inner untuk setiap tuple outer.
