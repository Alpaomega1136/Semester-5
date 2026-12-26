# Kumpulan Latihan Query Optimization

Latihan ini menggunakan konsep dari materi **Query Optimization**, terutama equivalence rules, selection/projection pushdown, join ordering, estimasi cardinality, heuristic optimization, dan cost-based optimization.

---

# Soal 1 — Selection Pushdown

Diketahui relasi:

$$
Mahasiswa(mid,nama,prodi)
$$

$$
KRS(mid,kid,nilai)
$$

Query:

$$
\Pi_{nama}
\left(
\sigma_{prodi='IF'}
\left(
Mahasiswa \bowtie KRS
\right)
\right)
$$

Diketahui:

- $n_{Mahasiswa}=10.000$
- hanya 1.000 mahasiswa berasal dari prodi IF
- $n_{KRS}=80.000$

Tentukan expression yang lebih baik untuk dievaluasi dan jelaskan alasannya.

## Jawaban 1

Expression awal:

$$
\Pi_{nama}
\left(
\sigma_{prodi='IF'}
\left(
Mahasiswa \bowtie KRS
\right)
\right)
$$

Kondisi:

$$
prodi='IF'
$$

hanya menggunakan atribut Mahasiswa.

Dengan selection pushdown:

$$
\sigma_{\theta}(R\bowtie S)
\equiv
(\sigma_{\theta}(R))\bowtie S
$$

maka:

$$
\boxed{
\Pi_{nama}
\left(
\sigma_{prodi='IF'}(Mahasiswa)
\bowtie
KRS
\right)
}
$$

Selection dilakukan lebih awal sehingga jumlah tuple Mahasiswa yang masuk ke join turun dari:

$$
10.000
$$

menjadi:

$$
1.000
$$

tuple.

Jadi expression hasil transformasi lebih baik karena ukuran input join menjadi lebih kecil.

---

# Soal 2 — Conjunctive Selection

Diketahui:

$$
Dosen(did,nama,fakultas,gaji)
$$

$$
Mengajar(did,kid,tahun)
$$

Query:

$$
\Pi_{nama,kid}
\left(
\sigma_{fakultas='STEI'\land tahun=2026}
\left(
Dosen\bowtie Mengajar
\right)
\right)
$$

Diketahui:

- $n_{Dosen}=5.000$
- hanya 500 Dosen berasal dari STEI
- $n_{Mengajar}=40.000$
- hanya 8.000 tuple Mengajar memiliki `tahun = 2026`

Tentukan expression yang lebih optimal.

## Jawaban 2

Kondisi dapat dipisahkan menjadi:

$$
fakultas='STEI'
$$

dan:

$$
tahun=2026
$$

Karena `fakultas` hanya milik Dosen dan `tahun` hanya milik Mengajar, selection dapat didorong ke masing-masing relasi.

Expression optimal:

$$
\boxed{
\Pi_{nama,kid}
\left(
\sigma_{fakultas='STEI'}(Dosen)
\bowtie
\sigma_{tahun=2026}(Mengajar)
\right)
}
$$

Ukuran input join berubah dari:

$$
5.000\text{ dan }40.000
$$

menjadi:

$$
500\text{ dan }8.000
$$

tuple.

---

# Soal 3 — Projection Pushdown

Diketahui:

$$
Customer(cid,nama,kota,alamat,email,noHP)
$$

$$
Purchase(cid,pid,tanggal,jumlah,total)
$$

Query:

$$
\Pi_{nama,pid}
\left(
\sigma_{kota='Bandung'}(Customer)
\bowtie
Purchase
\right)
$$

Untuk menghasilkan jawaban akhir, atribut yang dibutuhkan hanya:

- dari Customer: `cid`, `nama`, `kota`
- dari Purchase: `cid`, `pid`

Tuliskan expression yang menerapkan selection dan projection sedini mungkin.

## Jawaban 3

Selection dilakukan lebih dahulu:

$$
\sigma_{kota='Bandung'}(Customer)
$$

Setelah kondisi kota diperiksa, atribut `kota` tidak perlu dibawa ke join.

Dari Customer hanya diperlukan:

$$
cid,nama
$$

dan dari Purchase:

$$
cid,pid
$$

Maka expression menjadi:

$$
\boxed{
\Pi_{nama,pid}
\left(
\Pi_{cid,nama}
\left(
\sigma_{kota='Bandung'}(Customer)
\right)
\bowtie
\Pi_{cid,pid}(Purchase)
\right)
}
$$

Selection pushdown mengurangi jumlah tuple, sedangkan projection pushdown mengurangi jumlah atribut atau ukuran tuple intermediate.

---

# Soal 4 — Join Ordering

Diketahui:

$$
Pelanggan(pid,nama,status)
$$

$$
Peminjaman(pid,bid,tanggal)
$$

$$
Buku(bid,judul,kategori)
$$

Query:

$$
\Pi_{nama,judul}
\left(
\sigma_{status='VIP'}(Pelanggan)
\bowtie
Peminjaman
\bowtie
\sigma_{kategori='Referensi'}(Buku)
\right)
$$

Diketahui:

- $n_{Pelanggan}=20.000$
- hanya 200 Pelanggan berstatus VIP
- $n_{Peminjaman}=300.000$
- $n_{Buku}=50.000$
- terdapat 100 kategori Buku dengan distribusi uniform
- setiap Peminjaman mengacu ke satu Pelanggan dan satu Buku

Bandingkan:

### Plan A

$$
\left(
\sigma_{status='VIP'}(Pelanggan)
\bowtie
Peminjaman
\right)
\bowtie
\sigma_{kategori='Referensi'}(Buku)
$$

### Plan B

$$
\sigma_{status='VIP'}(Pelanggan)
\bowtie
\left(
Peminjaman
\bowtie
\sigma_{kategori='Referensi'}(Buku)
\right)
$$

Tentukan join order yang lebih baik berdasarkan ukuran intermediate result.

## Jawaban 4

Jumlah Pelanggan VIP:

$$
n_{VIP}=200
$$

Rata-rata Peminjaman per Pelanggan:

$$
\frac{300.000}{20.000}=15
$$

Intermediate Plan A:

$$
200\times15=3.000
$$

tuple.

Untuk Plan B, jumlah Buku Referensi:

$$
\frac{50.000}{100}=500
$$

Karena hanya $\frac1{100}$ Buku yang Referensi:

$$
n_{Peminjaman\bowtie BukuReferensi}
=
300.000\times\frac1{100}
=
3.000
$$

Jadi:

$$
Plan\ A=3.000
$$

dan:

$$
Plan\ B=3.000
$$

tuple intermediate.

Kesimpulan:

$$
\boxed{
\text{Berdasarkan cardinality saja, Plan A dan Plan B setara.}
}
$$

Optimizer masih perlu mempertimbangkan index, jumlah blok, algoritma join, pipelining, atau materialisasi.

---

# Soal 5 — Estimasi Cardinality Join

Diketahui:

$$
R(A,B)
$$

$$
S(A,C)
$$

$$
T(C,D)
$$

Statistik:

$$
n_R=10.000
$$

$$
n_S=20.000
$$

$$
n_T=5.000
$$

Distinct value:

$$
V(A,R)=1.000
$$

$$
V(A,S)=2.000
$$

$$
V(C,S)=500
$$

$$
V(C,T)=5.000
$$

Gunakan:

$$
n_{R\bowtie S}
=
\frac{n_Rn_S}
{\max(V(A,R),V(A,S))}
$$

dan:

$$
n_{S\bowtie T}
=
\frac{n_Sn_T}
{\max(V(C,S),V(C,T))}
$$

Bandingkan:

$$
(R\bowtie S)\bowtie T
$$

dan:

$$
R\bowtie(S\bowtie T)
$$

Join mana yang sebaiknya dilakukan lebih dahulu?

## Jawaban 5

Untuk:

$$
R\bowtie S
$$

$$
n_{R\bowtie S}
=
\frac{10.000\times20.000}{\max(1.000,2.000)}
$$

$$
=
\frac{200.000.000}{2.000}
=
100.000
$$

Maka:

$$
\boxed{n_{R\bowtie S}=100.000}
$$

Untuk:

$$
S\bowtie T
$$

$$
n_{S\bowtie T}
=
\frac{20.000\times5.000}{\max(500,5.000)}
$$

$$
=
\frac{100.000.000}{5.000}
=
20.000
$$

Maka:

$$
\boxed{n_{S\bowtie T}=20.000}
$$

Karena:

$$
20.000<100.000
$$

lebih baik menghitung:

$$
\boxed{S\bowtie T}
$$

terlebih dahulu.

Join order yang lebih baik:

$$
\boxed{
R\bowtie(S\bowtie T)
}
$$

---

# Soal 6 — Cost-Based Evaluation Plan

Diketahui:

$$
Customer(cid,nama,status)
$$

$$
Orders(oid,cid,total)
$$

Query:

$$
\Pi_{nama,oid}
\left(
\sigma_{status='Gold'}(Customer)
\bowtie
Orders
\right)
$$

Statistik:

- Customer memiliki 40.000 tuple dalam 4.000 blok.
- Orders memiliki 800.000 tuple dalam 40.000 blok.
- Terdapat 4 nilai status yang uniform.
- Terdapat secondary index pada `Customer.status` dengan tinggi 3.
- Terdapat clustered index pada `Orders.cid` dengan tinggi 3.
- Rata-rata terdapat 20 Orders per Customer.
- Satu blok Orders menampung 20 tuple.

Pertimbangkan dua cara mendapatkan Customer Gold:

### Alternatif A — Secondary Index

$$
Cost=h_i+n
$$

### Alternatif B — Linear Scan

$$
Cost=b_{Customer}
$$

Setelah Customer Gold diperoleh, gunakan indexed nested-loop join ke Orders.

Tentukan evaluation plan yang lebih baik.

## Jawaban 6

Jumlah Customer Gold:

$$
n_G
=
\frac{40.000}{4}
=
10.000
$$

### Secondary Index

$$
Cost_A
=
3+10.000
=
10.003
$$

### Linear Scan

$$
Cost_B
=
4.000
$$

Karena:

$$
4.000<10.003
$$

cara terbaik mendapatkan Customer Gold adalah:

$$
\boxed{\text{Linear Scan}}
$$

Blocking factor Customer:

$$
f_{Customer}
=
\frac{40.000}{4.000}
=
10
$$

Jumlah blok Customer Gold:

$$
b_G
=
\frac{10.000}{10}
=
1.000
$$

Untuk setiap Customer terdapat 20 Orders.

Karena satu blok Orders memuat 20 tuple:

$$
b_{match}=1
$$

Cost satu indexed lookup:

$$
c
=
3+1
=
4
$$

Cost indexed nested-loop join:

$$
Cost_{join}
=
b_G+n_G\times c
$$

$$
=
1.000+10.000\times4
=
41.000
$$

Total plan dengan linear scan:

$$
Total
=
4.000+41.000
=
45.000
$$

Jika selection menggunakan secondary index:

$$
Total
=
10.003+41.000
=
51.003
$$

| Plan | Cost |
|---|---:|
| Secondary index + indexed nested-loop | 51.003 |
| Linear scan + indexed nested-loop | **45.000** |

Evaluation plan optimal:

$$
\boxed{
\text{Linear scan Customer}
\rightarrow
\text{Indexed nested-loop join ke Orders}
}
$$

---

# Ringkasan Jawaban

| Soal | Konsep | Hasil Optimal |
|---|---|---|
| 1 | Selection pushdown | Selection Mahasiswa sebelum join |
| 2 | Conjunctive selection | Push selection ke masing-masing relasi |
| 3 | Projection pushdown | Buang atribut tidak diperlukan sebelum join |
| 4 | Join ordering | Kedua plan setara berdasarkan cardinality |
| 5 | Join-size estimation | Hitung $S\bowtie T$ lebih dahulu |
| 6 | Cost-based optimization | Linear scan Customer lalu indexed nested-loop |
