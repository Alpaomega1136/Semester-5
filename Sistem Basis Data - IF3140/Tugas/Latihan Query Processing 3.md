# Latihan Query Processing 3 — Sistem Marketplace

## Soal

Diketahui relasi:

$$
\textbf{Customer}=(\underline{cid},nama,kota,status)
$$

$$
\textbf{Orders}=(\underline{oid},cid,total,tanggal)
$$

Foreign key:

$$
Orders.cid\rightarrow Customer.cid
$$

Diasumsikan:

- Customer terdiri atas 40.000 tuple dalam 4.000 blok.
- Terdapat 4 nilai `status` dan 20 nilai `kota`.
- Distribusi `status` dan `kota` uniform serta independen.
- Terdapat secondary B+ tree index pada `Customer.status` dengan tinggi 3.
- `status` bukan candidate key.
- Tidak terdapat index pada `kota`.
- Orders terdiri atas 800.000 tuple dalam 40.000 blok.
- Orders tersebar uniform terhadap Customer.
- Terdapat clustered B+ tree index pada `Orders.cid` dengan tinggi 3.
- Matching order untuk satu customer berada pada blok-blok berurutan.
- Cost dihitung dalam block transfer.

Diketahui query:

$$
\Pi_{nama,oid,total}
\left(
\sigma_{status='Gold'\land kota='Bandung'}(Customer)
\bowtie Orders
\right)
$$

Gunakan secondary index untuk kondisi `status='Gold'`, cek kondisi `kota='Bandung'` di memory, lalu gunakan indexed nested-loop join untuk join dengan Orders. Tentukan cost dan jumlah tuple hasil.

---

## Jawaban

Definisikan:

$$
G=\sigma_{status='Gold'}(Customer)
$$

$$
A=\sigma_{kota='Bandung'}(G)
$$

$$
B=A\bowtie Orders
$$

### 1. Selection Status Gold

$$
n_G=\frac{40.000}{4}=10.000
$$

Secondary index non-key:

$$
Cost(G)=h_{status}+n_G
$$

$$
Cost(G)=3+10.000
$$

$$
\boxed{Cost(G)=10.003,\quad n_G=10.000}
$$

### 2. Filter Kota Bandung

$$
n_A=10.000\times\frac1{20}=500
$$

Pengecekan kota dilakukan di memory:

$$
\boxed{Cost(A)=0,\quad n_A=500}
$$

Blocking factor Customer:

$$
f_{Customer}=\frac{40.000}{4.000}=10
$$

$$
b_A=\frac{500}{10}=50
$$

### 3. Indexed Nested-Loop Join

Rata-rata order per customer:

$$
n_{order/customer}=\frac{800.000}{40.000}=20
$$

Blocking factor Orders:

$$
f_{Orders}=\frac{800.000}{40.000}=20
$$

Karena index clustered:

$$
b_{match}=
\left\lceil\frac{20}{20}\right\rceil=1
$$

Cost satu indexed lookup:

$$
c=h_{cid}+b_{match}=3+1=4
$$

Cost join:

$$
Cost(B)=b_A+n_A\times c
$$

$$
Cost(B)=50+500\times4=2.050
$$

Jumlah tuple hasil:

$$
n_B=500\times20=10.000
$$

$$
\boxed{Cost(B)=2.050,\quad n_B=10.000}
$$

Projection menggunakan pipeline:

$$
Cost=0
$$

### Total

$$
Total=10.003+0+2.050
$$

$$
\boxed{Total=12.053\text{ block transfers}}
$$

| Operasi | Algoritma | Cost | Banyak Tuple |
|---|---|---:|---:|
| Status Gold → G | Secondary index | 10.003 | 10.000 |
| Kota Bandung → A | Filter in memory | 0 | 500 |
| A ⋈ Orders → B | Indexed nested-loop join | 2.050 | 10.000 |
| Projection | Pipeline | 0 | 10.000 |
| **Total** |  | **12.053** | **10.000** |
