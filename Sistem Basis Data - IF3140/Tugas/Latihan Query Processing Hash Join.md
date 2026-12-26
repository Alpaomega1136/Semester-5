# Latihan Query Processing — Hash Join

# Soal

Diketahui relasi dalam sebuah sistem e-commerce sebagai berikut.

$$
\textbf{Customer}=(\underline{cid},nama,status)
$$

$$
\textbf{Orders}=(\underline{oid},cid,total,tanggal)
$$

Foreign key:

$$
Orders.cid \rightarrow Customer.cid
$$

Diasumsikan:

- Relasi **Customer** terdiri atas 20.000 tuple yang tersimpan dalam 2.000 blok.
- Relasi **Orders** terdiri atas 240.000 tuple yang tersimpan dalam 12.000 blok.
- Terdapat 4 nilai berbeda pada atribut `status`.
- Distribusi `status` diasumsikan uniform.
- Data Orders diasumsikan tersebar uniform terhadap Customer.
- Tidak terdapat index yang digunakan pada atribut `status`.
- Selection Customer dilakukan dengan linear scan.
- Hasil selection Customer digunakan pada hash join.
- Join dilakukan berdasarkan:

$$
Customer.cid=Orders.cid
$$

- Gunakan hasil selection Customer sebagai **build input**.
- Gunakan Orders sebagai **probe input**.
- Hash join dapat digunakan karena operasi merupakan equi-join.
- Diasumsikan recursive partitioning **tidak diperlukan**.
- Jumlah partisi hash yang digunakan:

$$
n_h=4
$$

- Gunakan rumus cost hash join:

$$
Cost_{hash}
=
3(b_r+b_s)+4n_h
$$

dengan:

- $r$ = probe relation
- $s$ = build relation
- $b_r$ = jumlah blok probe relation
- $b_s$ = jumlah blok build relation
- $n_h$ = jumlah partisi hash

- Projection akhir dilakukan dengan pipeline.
- Cost dihitung dalam jumlah **block transfer**.

Diketahui query:

$$
\Pi_{nama,oid,total}
\left(
\sigma_{status='Gold'}(Customer)
\bowtie
Orders
\right)
$$

Tentukan:

1. Cost dan jumlah tuple hasil selection Customer Gold.
2. Jumlah blok hasil selection Customer Gold.
3. Relasi mana yang menjadi build input dan probe input.
4. Cost hash join.
5. Jumlah tuple hasil join.
6. Cost projection.
7. Total cost seluruh evaluation plan.

---

# Jawaban

Definisikan:

$$
A=
\sigma_{status='Gold'}(Customer)
$$

dan:

$$
B=
A\bowtie Orders
$$

## 1. Selection Customer Gold

Karena tidak digunakan index pada `status`, selection dilakukan dengan linear scan.

$$
Cost(A)
=
b_{Customer}
$$

$$
Cost(A)=2.000
$$

Karena terdapat 4 nilai status dengan distribusi uniform:

$$
n_A
=
\frac{20.000}{4}
$$

$$
\boxed{n_A=5.000}
$$

Jadi:

$$
\boxed{Cost(A)=2.000}
$$

---

## 2. Jumlah Blok A

Blocking factor Customer:

$$
f_{Customer}
=
\frac{20.000}{2.000}
$$

$$
f_{Customer}=10
$$

tuple per blok.

Karena ukuran tuple hasil selection sama dengan Customer:

$$
b_A
=
\left\lceil
\frac{5.000}{10}
\right\rceil
$$

$$
\boxed{b_A=500}
$$

---

## 3. Build Input dan Probe Input

Untuk hash join, relasi yang lebih kecil sebaiknya digunakan sebagai **build input**.

Jumlah blok:

$$
b_A=500
$$

sedangkan:

$$
b_{Orders}=12.000
$$

Karena:

$$
500<12.000
$$

maka:

$$
\boxed{A=\text{build input}}
$$

dan:

$$
\boxed{Orders=\text{probe input}}
$$

Secara konsep:

```text
A (Customer Gold)
      ↓
 hash partition
      ↓
 build hash table

Orders
      ↓
 hash partition
      ↓
 probe matching Customer
```

---

## 4. Cost Hash Join

Diketahui:

$$
b_r=12.000
$$

untuk Orders sebagai probe input.

Dan:

$$
b_s=500
$$

untuk A sebagai build input.

Jumlah partisi:

$$
n_h=4
$$

Gunakan:

$$
Cost_{hash}
=
3(b_r+b_s)+4n_h
$$

Substitusi:

$$
Cost_{hash}
=
3(12.000+500)+4(4)
$$

$$
=
3(12.500)+16
$$

$$
=
37.500+16
$$

$$
\boxed{Cost_{hash}=37.516}
$$

block transfer.

---

## 5. Jumlah Tuple Hasil Join

Foreign key:

$$
Orders.cid\rightarrow Customer.cid
$$

Artinya setiap tuple Orders mengacu ke satu Customer.

Customer Gold adalah:

$$
\frac{1}{4}
$$

dari seluruh Customer.

Dengan asumsi Orders tersebar uniform terhadap Customer, sekitar:

$$
\frac{1}{4}
$$

dari seluruh Orders dimiliki Customer Gold.

Maka:

$$
n_B
=
240.000\times\frac14
$$

$$
\boxed{n_B=60.000}
$$

tuple.

---

## 6. Projection

Projection:

$$
\Pi_{nama,oid,total}(B)
$$

dilakukan menggunakan pipeline.

Maka additional I/O cost:

$$
\boxed{Cost_{projection}=0}
$$

Estimasi jumlah tuple akhir:

$$
\boxed{n_{final}=60.000}
$$

---

## 7. Total Cost

Total cost terdiri atas:

- selection Customer Gold,
- hash join,
- projection.

Maka:

$$
Total
=
Cost(A)+Cost_{hash}+Cost_{projection}
$$

$$
=
2.000+37.516+0
$$

$$
\boxed{Total=39.516\text{ block transfers}}
$$

---

# Ringkasan

| Operasi | Algoritma | Cost | Banyak Tuple |
|---|---|---:|---:|
| Selection Customer Gold → A | Linear scan | 2.000 | 5.000 |
| A ⋈ Orders → B | Hash join | 37.516 | 60.000 |
| Projection | Pipeline | 0 | 60.000 |
| **Total** |  | **39.516** | **60.000** |

Pada hash join ini, hasil selection Customer dipilih sebagai **build input** karena ukurannya lebih kecil daripada Orders. Hash join cocok digunakan karena kondisi join merupakan equi-join pada atribut `cid`.
