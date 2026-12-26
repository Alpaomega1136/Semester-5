![[Pasted image 20261027205033.png]]
## Exercise — Multiversion Timestamp Ordering (MVTO)

Diketahui:

- `TS(T1) = 1`, `TS(T2) = 2`, `TS(T3) = 3`
    
- Semua versi awal memiliki `R-TS = 0` dan `W-TS = 0`.
    
- Notasi: `TS(Xᵢ) = (R-TS, W-TS)`, dengan i menunjukkan timestamp pembuat versi.
    

### 1. Tabel penyelesaian

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(A)|||Membaca A₀, TS(A₀) = (1,0)|
||R2(A)||Membaca A₀, TS(A₀) = (2,0)|
|||R3(B)|Membaca B₀, TS(B₀) = (3,0)|
|R1(B)|||Membaca B₀, TS(B₀) = (3,0)|
|||W3(C)|Membuat versi C₃, TS(C₃) = (3,3)|
||W2(C)||Membuat versi C₂, TS(C₂) = (2,2)|
|R1(C)|||Membaca C₀, TS(C₀) = (1,0)|
|C1 ✓|||Commit T1|
||R2(D)||Membaca D₀, TS(D₀) = (2,0)|
|||W3(B)|Membuat versi B₃, TS(B₃) = (3,3)|
|||C3 ✓|Commit T3|
||W2(D)||Membuat versi D₂, TS(D₂) = (2,2)|
||C2 ✓||Commit T2|

### 2. Pemeriksaan operasi penting

W2(C) — Tidak Abort

T3 telah membuat C₃, tetapi T2 memiliki timestamp 2. Oleh karena itu, T2 memilih C₀, bukan C₃.

\[ TS(T2)=2\ge R\text{-}TS(C_0)=0 \]

Sehingga diperbolehkan membuat versi C₂ dengan `TS(C₂) = (2,2)`.

R1(C) — Berhasil

Walaupun C₂ dan C₃ sudah dibuat, T1 memiliki timestamp 1 sehingga membaca versi C₀.

\[ W\text{-}TS(C_0)=0\le TS(T1)=1 \]

Setelah pembacaan, `TS(C₀) = (1,0)`.

W3(B) — Tidak Abort

Versi B₀ memiliki R-TS = 3.

\[ TS(T3)=3\ge R\text{-}TS(B_0)=3 \]

Sehingga diperbolehkan membuat versi B₃ dengan `TS(B₃) = (3,3)`.

### 3. Kondisi akhir seluruh versi

|Data|Versi|R-TS|W-TS|
|---|---|---|---|
|A|A₀|2|0|
|B|B₀|3|0|
|B|B₃|3|3|
|C|C₀|1|0|
|C|C₂|2|2|
|C|C₃|3|3|
|D|D₀|2|0|
|D|D₂|2|2|

Versi terbaru berdasarkan W-TS adalah A₀, B₃, C₃, dan D₂.

### 4. Final Schedule

```
R1(A); R2(A); R3(B); R1(B); W3(C);
W2(C); R1(C); C1; R2(D); W3(B);
C3; W2(D); C2;
```

### 5. Kesimpulan

|Transaksi|Status|Keterangan|
|---|---|---|
|T1|COMMIT|Seluruh READ berhasil|
|T2|COMMIT|Berhasil membuat C₂ dan D₂|
|T3|COMMIT|Berhasil membuat C₃ dan B₃|

Semua transaksi berhasil commit tanpa abort atau rollback.

Hal ini karena pada MVTO, transaksi dapat membaca versi lama dan melakukan WRITE dengan membuat versi baru selama memenuhi aturan timestamp. Oleh karena itu, tidak diperlukan restart transaksi, dan final schedule tetap sama dengan urutan instruksi awal.

![[Pasted image 20261027230921.png]]
## Final Schedule — Multiversion Two-Phase Locking (MV2PL)

Berdasarkan proses sebelumnya, final schedule yang dihasilkan adalah:

```
R1(A); R2(A); R3(B); R1(B); W3(C);
R1(C); C1; W3(B); C3;
W2(C); R2(D); W2(D); C2;
```

### Tabel Final Schedule

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(A)|||Baca A₀, tanpa lock, TS(T1) = 0|
||R2(A)||S-Lock(A), baca A₀|
|||R3(B)|S-Lock(B), baca B₀|
|R1(B)|||Baca B₀, tanpa lock|
|||W3(C)|X-Lock(C), buat versi C₃ dengan W-TS = ∞|
||W2(C) — WAIT||Menunggu X-Lock(C) dilepaskan T3|
|R1(C)|||Baca C₀, tanpa lock|
|C1 ✓|||Commit T1, ts-counter = 0|
|||W3(B)|Upgrade X-Lock(B), buat B₃ dengan W-TS = ∞|
|||C3 ✓|TS(T3) = 1, ts-counter = 1, semua lock T3 dilepas|
||W2(C)||X-Lock(C), buat C₂ dengan W-TS = ∞|
||R2(D)||S-Lock(D), baca D₀|
||W2(D)||Upgrade X-Lock(D), buat D₂ dengan W-TS = ∞|
||C2 ✓||TS(T2) = 2, ts-counter = 2, semua lock T2 dilepas|

### Perbandingan Schedule Awal dan Final

Schedule awal:

```
R1(A); R2(A); R3(B); R1(B); W3(C);
W2(C); R1(C); C1; R2(D); W3(B);
C3; W2(D); C2;
```

Final schedule:

```
R1(A); R2(A); R3(B); R1(B); W3(C);
R1(C); C1; W3(B); C3;
W2(C); R2(D); W2(D); C2;
```

Perbedaan utamanya adalah W2(C) dan R2(D) harus ditunda hingga T3 melakukan commit, karena T2 masih menunggu X-Lock(C) yang dipegang T3.

### Kondisi Akhir

|Transaksi|Status|Timestamp|
|---|---|---|
|T1|COMMIT|0|
|T2|COMMIT|2|
|T3|COMMIT|1|

Kesimpulan: Semua transaksi berhasil commit tanpa abort. T2 hanya mengalami WAIT, kemudian melanjutkan eksekusi setelah T3 commit dan melepaskan lock. Urutan commit adalah T1 → T3 → T2, dengan nilai akhir `ts-counter = 2`.

![[Pasted image 20261027230854.png]]

# Soal 3 — Snapshot Isolation (First-Committer-Wins)

## 1. Diketahui

Nilai awal database:

|Data|Nilai|Versi|
|---|---|---|
|A|10|A₀|
|B|20|B₀|
|C|0|C₀|
|D|30|D₀|

Urutan operasi:

```
R1(A); R2(A); R3(B); R1(B);
C:=50; W3(C); C:=35; W2(C);
R1(C); C1; R2(D);
B:=B-0.1*C; W3(B); C3;
D:=0.2*D+A; W2(D); C2;
```

Asumsi: Transaksi yang mengalami abort akan di-restart sampai berhasil commit. Setiap transaksi membaca snapshot saat mulai, dan perubahan sementara hanya menjadi permanen ketika commit berhasil.

## 2. Tabel penyelesaian Snapshot Isolation

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(A)|||Membaca A₀ = 10|
||R2(A)||Membaca A₀ = 10|
|||R3(B)|Membaca B₀ = 20|
|R1(B)|||Membaca B₀ = 20|
|||C := 50|Nilai lokal C milik T3 = 50|
|||W3(C)|Versi sementara C(T3) = 50|
||C := 35||Nilai lokal C milik T2 = 35|
||W2(C)||Versi sementara C(T2) = 35|
|R1(C)|||Membaca C₀ = 0 dari snapshot T1|
|C1 ✓|||Commit T1, tidak mengubah data|
||R2(D)||Membaca D₀ = 30|
|||B := B − 0.1 × C|B = 20 − 0.1 × 50 = 15|
|||W3(B)|Versi sementara B(T3) = 15|
|||C3 ✓|Commit T3, menghasilkan C₁ = 50 dan B₁ = 15|
||D := 0.2 × D + A||D = 0.2 × 30 + 10 = 16|
||W2(D)||Versi sementara D(T2) = 16|
||C2 ✕ — Abort||T2 kalah First-Committer-Wins karena konflik W2(C) dengan W3(C)|
||Rollback T2||Buang perubahan sementara C(T2) = 35 dan D(T2) = 16|
|Restart T2'||||
||R2'(A)||Snapshot baru setelah T3 commit, membaca A₀ = 10|
||C := 35||Nilai lokal C milik T2' = 35|
||W2'(C)||Versi sementara C(T2') = 35|
||R2'(D)||Membaca D₀ = 30|
||D := 0.2 × D + A||D = 0.2 × 30 + 10 = 16|
||W2'(D)||Versi sementara D(T2') = 16|
||C2' ✓||Commit T2', menghasilkan C₂ = 35 dan D₁ = 16|

## 3. Penjelasan Abort dan Rollback

T2 dan T3 sama-sama melakukan operasi WRITE terhadap data C.

T3 menulis C = 50, sedangkan T2 menulis C = 35. Karena keduanya berjalan secara konkuren, terjadi konflik penulisan.

T3 melakukan commit terlebih dahulu, sehingga berdasarkan aturan First-Committer-Wins, T3 berhasil dan T2 harus abort ketika mencoba commit.

Rollback T2 dilakukan dengan membuang seluruh perubahan sementaranya, yaitu C = 35 dan D = 16. Perubahan milik T3 tetap tersimpan.

Setelah rollback, T2 dijalankan ulang sebagai T2' dengan snapshot baru:

`A = 10, B = 15, C = 50, D = 30`

T2' melakukan WRITE terhadap C dan D kembali. Karena T3 sudah selesai sebelum T2' dimulai dan tidak ada konflik baru, T2' berhasil commit.

## 4. Final Schedule

```
R1(A); R2(A); R3(B); R1(B);
W3(C); W2(C); R1(C); C1;
R2(D); W3(B); C3;
W2(D); A2;

R2'(A); W2'(C); R2'(D);
W2'(D); C2';
```

`A2` menyatakan abort T2, sedangkan tanda petik (`'`) menunjukkan transaksi T2 yang dijalankan ulang.

## 5. Versi Data Akhir

|Data|Versi|Nilai|Keterangan|
|---|---|---|---|
|A|A₀|10|Versi awal|
|B|B₀|20|Versi awal|
|B|B₁|15|Commit T3|
|C|C₀|0|Versi awal|
|C|C₁|50|Commit T3|
|C|C₂|35|Commit T2'|
|D|D₀|30|Versi awal|
|D|D₁|16|Commit T2'|

Versi sementara dari eksekusi T2 pertama tidak disimpan sebagai versi committed karena telah di-rollback.

Nilai akhir database setelah restart

A

# 10

B

# 15

C

# 35

D

# 16

## 6. Kesimpulan

|Transaksi|Hasil|Keterangan|
|---|---|---|
|T1|COMMIT|Read-only, tidak mengubah data|
|T3|COMMIT|First-Committer-Wins pada data C|
|T2|ABORT|Konflik penulisan C dengan T3|
|T2'|COMMIT|Restart menggunakan snapshot baru|

Kesimpulan akhir: T1 dan T3 berhasil commit, sedangkan T2 mengalami abort karena konflik penulisan pada C. Setelah rollback, T2 dijalankan ulang menggunakan snapshot baru dan berhasil commit. Dengan asumsi restart tersebut, nilai akhir database adalah A = 10, B = 15, C = 35, dan D = 16.

Catatan: Penamaan versi menggunakan urutan commit yang berhasil. Restart T2 merupakan asumsi tambahan agar seluruh transaksi akhirnya berhasil, bukan kewajiban otomatis dari aturan Snapshot Isolation.