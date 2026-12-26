# Latihan Query Processing 1 — Sistem Akademik

## Soal

Diketahui relasi dalam skema basis data relasional sebuah sistem akademik sebagai berikut.

$$
\textbf{Mahasiswa}=(\underline{mid}, nama, semester, prodi)
$$

$$
\textbf{MataKuliah}=(\underline{kid}, namaMK, sks, dosen)
$$

$$
\textbf{KRS}=(mid,kid,nilai)
$$

Foreign key:

$$
KRS(mid)\rightarrow Mahasiswa(mid)
$$

$$
KRS(kid)\rightarrow MataKuliah(kid)
$$

Diasumsikan:

- Relasi Mahasiswa terdiri atas 12.000 tuple yang tersimpan dalam 1.200 blok.
- Relasi MataKuliah terdiri atas 24.000 tuple yang tersimpan dalam 2.400 blok.
- Relasi KRS terdiri atas 360.000 tuple yang tersimpan dalam 18.000 blok.
- Terdapat 300 dosen berbeda.
- Semester mahasiswa berada pada rentang 1 sampai 8.
- Distribusi nilai `dosen` dan `semester` diasumsikan uniform.
- Data KRS diasumsikan tersebar uniform terhadap MataKuliah.
- Ukuran tuple hasil join MataKuliah dengan KRS adalah 2 kali ukuran tuple KRS.
- Tidak terdapat index pada atribut `dosen` maupun `semester`.
- Evaluasi menggunakan pipeline, kecuali apabila dibutuhkan materialisasi.
- Join menggunakan nested-loop join dengan asumsi worst case.

Diketahui query:

$$
\Pi_{nama}
\left(
\sigma_{semester\geq7}(Mahasiswa)
\bowtie
\left(
\sigma_{dosen='Dr.\ Andi'}(MataKuliah)
\bowtie KRS
\right)
\right)
$$

Tuliskan evaluation plan, estimasikan cost setiap operasi, dan estimasikan jumlah tuple yang dihasilkan.

---

## Jawaban

Definisikan:

$$
A=\sigma_{dosen='Dr.\ Andi'}(MataKuliah)
$$

$$
B=A\bowtie KRS
$$

$$
C=\sigma_{semester\geq7}(Mahasiswa)
$$

$$
D=C\bowtie B
$$

### 1. Selection MataKuliah

Tidak terdapat index pada `dosen`, sehingga digunakan linear scan.

$$
Cost(A)=b_{MataKuliah}=2.400
$$

Karena terdapat 300 dosen berbeda:

$$
n_A=\frac{24.000}{300}=80
$$

$$
\boxed{Cost(A)=2.400,\quad n_A=80}
$$

### 2. Join A dengan KRS

A menjadi outer relation dan KRS menjadi inner relation.

$$
Cost(B)=n_A\times b_{KRS}
$$

$$
Cost(B)=80\times18.000=1.440.000
$$

Karena A mewakili $\frac{1}{300}$ dari MataKuliah:

$$
n_B=\frac{360.000}{300}=1.200
$$

Blocking factor KRS:

$$
f_{KRS}=\frac{360.000}{18.000}=20
$$

Tuple B berukuran 2 kali tuple KRS:

$$
f_B=\frac{20}{2}=10
$$

$$
b_B=\frac{1.200}{10}=120
$$

B perlu dimaterialisasi sebelum menjadi inner relation berikutnya:

$$
Cost_{materialisasiB}=120
$$

$$
\boxed{Cost(B)=1.440.000,\quad n_B=1.200,\quad b_B=120}
$$

### 3. Selection Mahasiswa

Tidak terdapat index pada `semester`:

$$
Cost(C)=1.200
$$

Semester yang memenuhi adalah 7 dan 8 dari 8 kemungkinan nilai:

$$
n_C=12.000\times\frac{2}{8}=3.000
$$

$$
\boxed{Cost(C)=1.200,\quad n_C=3.000}
$$

### 4. Join C dengan B

C menjadi outer relation dan B menjadi inner relation.

$$
Cost(D)=n_C\times b_B
$$

$$
Cost(D)=3.000\times120=360.000
$$

Proporsi mahasiswa semester 7 atau 8 adalah:

$$
\frac{2}{8}=\frac14
$$

Sehingga:

$$
n_D=1.200\times\frac14=300
$$

$$
\boxed{Cost(D)=360.000,\quad n_D=300}
$$

### 5. Projection

Projection dilakukan dengan pipeline:

$$
\boxed{Cost=0}
$$

Estimasi tuple akhir:

$$
\boxed{n_{final}=300}
$$

### Total

$$
Total=2.400+1.440.000+120+1.200+360.000
$$

$$
\boxed{Total=1.803.720\text{ block transfers}}
$$

| Operasi | Cost | Banyak Tuple |
|---|---:|---:|
| Selection MataKuliah → A | 2.400 | 80 |
| Join A dengan KRS → B | 1.440.000 | 1.200 |
| Materialisasi B | 120 | 1.200 |
| Selection Mahasiswa → C | 1.200 | 3.000 |
| Join C dengan B → D | 360.000 | 300 |
| Projection | 0 | 300 |
| **Total** | **1.803.720** | **300** |
