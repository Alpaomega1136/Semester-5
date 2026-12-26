# Latihan Query Optimization 2

# Soal

Diketahui relasi dalam skema basis data relasional sebuah sistem marketplace sebagai berikut.

$$
\textbf{Customer}=(\underline{cid},nama,kota)
$$

$$
\textbf{Product}=(\underline{pid},namaProduk,kategori,harga)
$$

$$
\textbf{Purchase}=(tid,cid,pid,total)
$$

Foreign key:

$$
Purchase.cid \rightarrow Customer.cid
$$

$$
Purchase.pid \rightarrow Product.pid
$$

Diasumsikan:

- Relasi **Customer** terdiri atas 30.000 tuple yang tersimpan dalam 3.000 blok.
- Relasi **Product** terdiri atas 12.000 tuple yang tersimpan dalam 1.200 blok.
- Relasi **Purchase** terdiri atas 360.000 tuple yang tersimpan dalam 18.000 blok.
- Terdapat 15 kota berbeda pada atribut `kota`.
- Terdapat 6 kategori berbeda pada atribut `kategori`.
- Distribusi `kota` dan `kategori` diasumsikan uniform.
- Purchase diasumsikan tersebar uniform terhadap Customer dan Product.
- Terdapat **secondary B+ tree index** pada `Customer.kota` dengan tinggi index 2.
- `kota` bukan candidate key.
- Terdapat **primary B+ tree index** pada `Product.pid` dengan tinggi index 3.
- Terdapat **clustered B+ tree index** pada `Purchase.cid` dengan tinggi index 3.
- Tidak terdapat index pada `Product.kategori`.
- Sistem menyediakan:

$$
M=102
$$

blok buffer.

- Ukuran tuple hasil join `Product` dengan `Purchase` diasumsikan 2 kali ukuran tuple Purchase.
- Untuk secondary index pada non-key digunakan asumsi worst case:

$$
Cost=h_i+n
$$

- Untuk primary index equality pada key:

$$
Cost=h_i+1
$$

- Untuk indexed nested-loop join:

$$
Cost=b_r+n_r\times c
$$

- Jika intermediate result langsung menjadi **outer relation** dan diteruskan melalui pipeline, tidak perlu dimaterialisasi. Pada kondisi ini, cost membaca kembali outer relation dari disk tidak dihitung.
- Jika intermediate result harus menjadi **inner relation** yang dibaca berulang kali, intermediate result tersebut dimaterialisasi.
- Cost dihitung dalam jumlah block transfer.

Diketahui query:

$$
\Pi_{nama,namaProduk}
\left(
\sigma_{kota='Bandung'}(Customer)
\bowtie
Purchase
\bowtie
\sigma_{kategori='Elektronik'}(Product)
\right)
$$

Query mencari nama Customer dari Bandung beserta nama Product kategori Elektronik yang pernah dibelinya.

Terdapat dua candidate evaluation plan berikut.

## Plan 1

Lakukan operasi dalam urutan:

$$
A=\sigma_{kategori='Elektronik'}(Product)
$$

$$
B=A\bowtie Purchase
$$

$$
C=\sigma_{kota='Bandung'}(Customer)
$$

$$
D=C\bowtie B
$$

Dengan ketentuan:

- A dihitung menggunakan linear scan.
- B dihitung menggunakan block nested-loop join dengan A sebagai outer.
- B dimaterialisasi karena akan menjadi inner relation pada join berikutnya.
- C dihitung menggunakan secondary index pada `Customer.kota`.
- D dihitung menggunakan nested-loop join dengan C sebagai outer dan B sebagai inner.

## Plan 2

Gunakan ekspresi ekuivalen:

$$
\Pi_{nama,namaProduk}
\left(
\sigma_{kategori='Elektronik'}
\left(
\left(
\sigma_{kota='Bandung'}(Customer)
\bowtie
Purchase
\right)
\bowtie
Product
\right)
\right)
$$

Dengan ketentuan:

- C dihitung menggunakan secondary index pada `Customer.kota`.
- C di-join dengan Purchase menggunakan indexed nested-loop join dan index `Purchase.cid`.
- Hasil join tersebut langsung dipipeline sebagai outer relation ke join berikutnya.
- Product menjadi inner relation.
- Join ke Product menggunakan primary index `Product.pid`.
- Setelah tuple Product ditemukan, kondisi `kategori='Elektronik'` diperiksa.
- Intermediate result sebelum join ke Product **tidak dimaterialisasi**.

Jawablah:

1. Hitung estimated cost dan cardinality setiap operasi pada **Plan 1**.
2. Hitung estimated cost dan cardinality setiap operasi pada **Plan 2**.
3. Tentukan plan dengan estimated cost yang lebih kecil.
4. Jelaskan mengapa Plan 2 tidak perlu mematerialisasi hasil join Customer dengan Purchase.
5. Jelaskan equivalence rule yang membuat Plan 2 tetap menghasilkan hasil query yang sama dengan Plan 1.

---

# Jawaban

## 1. Plan 1

### A. Selection Product Elektronik

$$
A=\sigma_{kategori='Elektronik'}(Product)
$$

Tidak terdapat index pada `kategori`, sehingga digunakan linear scan.

$$
Cost(A)=b_{Product}=1.200
$$

Terdapat 6 kategori dengan distribusi uniform:

$$
n_A=\frac{12.000}{6}=2.000
$$

Blocking factor Product:

$$
f_{Product}
=
\frac{12.000}{1.200}
=
10
$$

Maka:

$$
b_A
=
\frac{2.000}{10}
=
200
$$

Sehingga:

$$
\boxed{Cost(A)=1.200}
$$

$$
\boxed{n_A=2.000}
$$

$$
\boxed{b_A=200}
$$

### B. Join A dengan Purchase

$$
B=A\bowtie Purchase
$$

Digunakan block nested-loop join dengan A sebagai outer.

Diketahui:

$$
M-2=100
$$

Maka:

$$
Cost(B)
=
\left\lceil
\frac{b_A}{M-2}
\right\rceil
\times b_{Purchase}
+
b_A
$$

$$
Cost(B)
=
\left\lceil
\frac{200}{100}
\right\rceil
\times18.000
+
200
$$

$$
Cost(B)
=
2\times18.000+200
$$

$$
\boxed{Cost(B)=36.200}
$$

Karena Product Elektronik adalah:

$$
\frac{1}{6}
$$

dari seluruh Product dan Purchase uniform terhadap Product:

$$
n_B
=
360.000\times\frac{1}{6}
$$

$$
\boxed{n_B=60.000}
$$

Blocking factor Purchase:

$$
f_{Purchase}
=
\frac{360.000}{18.000}
=
20
$$

Tuple hasil B berukuran 2 kali tuple Purchase:

$$
f_B
=
\frac{20}{2}
=
10
$$

Sehingga:

$$
b_B
=
\frac{60.000}{10}
=
6.000
$$

Karena B akan digunakan sebagai inner relation pada join berikutnya, B dimaterialisasi:

$$
Cost_{materialisasiB}=b_B
$$

$$
\boxed{Cost_{materialisasiB}=6.000}
$$

### C. Selection Customer Bandung

$$
C=\sigma_{kota='Bandung'}(Customer)
$$

Terdapat 15 kota berbeda:

$$
n_C
=
\frac{30.000}{15}
=
2.000
$$

Karena digunakan secondary index non-key dengan tinggi 2:

$$
Cost(C)
=
h_{kota}+n_C
$$

$$
Cost(C)
=
2+2.000
$$

$$
\boxed{Cost(C)=2.002}
$$

Blocking factor Customer:

$$
f_{Customer}
=
\frac{30.000}{3.000}
=
10
$$

Maka:

$$
b_C
=
\frac{2.000}{10}
=
200
$$

### D. Join C dengan B

$$
D=C\bowtie B
$$

C menjadi outer dan B menjadi inner.

Nested-loop join:

$$
Cost(D)
=
n_C\times b_B
$$

$$
Cost(D)
=
2.000\times6.000
$$

$$
\boxed{Cost(D)=12.000.000}
$$

Untuk cardinality, terdapat rata-rata:

$$
\frac{360.000}{30.000}
=
12
$$

Purchase per Customer.

Customer Bandung berjumlah 2.000:

$$
2.000\times12
=
24.000
$$

Purchase berasal dari Customer Bandung.

Karena hanya:

$$
\frac16
$$

Product yang termasuk Elektronik:

$$
n_D
=
24.000\times\frac16
$$

$$
\boxed{n_D=4.000}
$$

Projection menggunakan pipeline:

$$
Cost=0
$$

### Total Cost Plan 1

$$
Total_1
=
1.200
+
36.200
+
6.000
+
2.002
+
12.000.000
$$

$$
\boxed{Total_1=12.045.402}
$$

Jadi:

$$
\boxed{n_{final}=4.000}
$$

---

## 2. Plan 2

Plan 2 memulai evaluasi dari Customer Bandung.

### A. Selection Customer Bandung

Sama seperti sebelumnya:

$$
n_C=2.000
$$

$$
b_C=200
$$

$$
\boxed{Cost(C)=2.002}
$$

### B. Join Customer Bandung dengan Purchase

Misalkan:

$$
E=C\bowtie Purchase
$$

C menjadi outer relation dan Purchase menjadi inner relation.

Terdapat clustered index pada:

```text
Purchase.cid
```

Rata-rata Purchase per Customer:

$$
n_{purchase/customer}
=
\frac{360.000}{30.000}
=
12
$$

Blocking factor Purchase:

$$
f_{Purchase}
=
20
$$

Karena index clustered:

$$
b_{match}
=
\left\lceil
\frac{12}{20}
\right\rceil
=
1
$$

Cost satu indexed lookup:

$$
c
=
h_{cid}+b_{match}
$$

$$
c
=
3+1
=
4
$$

Indexed nested-loop join:

$$
Cost(E)
=
b_C+n_C\times c
$$

$$
Cost(E)
=
200+2.000\times4
$$

$$
\boxed{Cost(E)=8.200}
$$

Jumlah tuple E:

$$
n_E
=
2.000\times12
$$

$$
\boxed{n_E=24.000}
$$

### C. Join E dengan Product

Hasil E langsung digunakan sebagai **outer relation**.

Karena menggunakan pipeline, E tidak ditulis ke disk terlebih dahulu.

Untuk setiap tuple E, atribut `pid` digunakan untuk mencari Product dengan primary index.

Tinggi primary index:

$$
h_{pid}=3
$$

Karena `pid` adalah primary key:

$$
c_{Product}
=
h_{pid}+1
$$

$$
c_{Product}=4
$$

Karena E dipipeline sebagai outer, additional cost join adalah:

$$
Cost(F)
=
n_E\times c_{Product}
$$

$$
Cost(F)
=
24.000\times4
$$

$$
\boxed{Cost(F)=96.000}
$$

Setelah Product ditemukan, kondisi:

$$
kategori='Elektronik'
$$

diperiksa.

Karena terdapat 6 kategori uniform:

$$
n_F
=
24.000\times\frac16
$$

$$
\boxed{n_F=4.000}
$$

Projection menggunakan pipeline:

$$
Cost=0
$$

### Total Cost Plan 2

$$
Total_2
=
2.002
+
8.200
+
96.000
$$

$$
\boxed{Total_2=106.202}
$$

Jumlah tuple akhir:

$$
\boxed{n_{final}=4.000}
$$

---

## 3. Perbandingan Plan

| Evaluation Plan | Estimated Cost | Tuple Akhir |
|---|---:|---:|
| Plan 1 | 12.045.402 | 4.000 |
| Plan 2 | 106.202 | 4.000 |

Plan dengan estimated cost lebih kecil adalah:

$$
\boxed{\text{Plan 2}}
$$

Selisih cost:

$$
12.045.402-106.202
=
11.939.200
$$

block transfer.

---

## 4. Mengapa E Tidak Perlu Dimaterialisasi?

Pada Plan 2:

$$
E=C\bowtie Purchase
$$

menjadi **outer relation** pada indexed nested-loop join berikutnya dengan Product.

Tuple E dapat langsung diteruskan:

```text
C ⋈ Purchase
      ↓
 tuple E
      ↓
lookup Product.pid
      ↓
cek kategori
```

Setiap tuple E hanya perlu digunakan satu kali.

Karena itu tidak diperlukan temporary relation E di disk.

Dengan kata lain:

$$
\boxed{
E\text{ sebagai outer}
\Rightarrow
\text{pipeline dapat digunakan}
}
$$

Berbeda dengan B pada Plan 1 yang menjadi inner relation dan harus dapat dibaca berulang kali.

---

## 5. Equivalence Rule

Query awal dapat dipandang sebagai:

$$
C\bowtie(Purchase\bowtie A)
$$

dengan:

$$
C=\sigma_{kota='Bandung'}(Customer)
$$

dan:

$$
A=\sigma_{kategori='Elektronik'}(Product)
$$

Natural/equi-join bersifat asosiatif:

$$
R\bowtie(S\bowtie T)
\equiv
(R\bowtie S)\bowtie T
$$

Sehingga:

$$
C\bowtie(Purchase\bowtie Product)
$$

dapat dievaluasi menjadi:

$$
(C\bowtie Purchase)\bowtie Product
$$

Selain itu, selection yang hanya bergantung pada atribut Product dapat dituliskan sebagai:

$$
R\bowtie\sigma_{\theta}(Product)
$$

atau secara ekuivalen:

$$
\sigma_{\theta}(R\bowtie Product)
$$

selama kondisi $\theta$ hanya menggunakan atribut Product.

Karena:

$$
\theta=(kategori='Elektronik')
$$

hanya menggunakan atribut Product, pemindahan pengecekan kategori ke setelah lookup Product tetap menghasilkan hasil yang sama.

Jadi kedua plan menghasilkan:

$$
\boxed{4.000\text{ tuple}}
$$

tetapi dengan estimated cost yang sangat berbeda.
