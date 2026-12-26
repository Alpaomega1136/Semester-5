![[Pasted image 20261021103131.png]]

## Tabel Final Timestamp Ordering

Timestamp awal: T1 = 1, T2 = 2, T3 = 3.

Notasi nilai data: `(R-TS, W-TS)`.

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|Schedule awal||||
|R1(A)|||A = (1,0)|
||R2(A)||A = (2,0)|
|||R3(B)|B = (3,0)|
||R2(C)||C = (2,0)|
||R2(B)||B = (3,0)|
|W1(A) ✕|||Abort T1: 1 < R-TS(A) = 2|
|W1(C)|||Dilewati|
|C1|||Dilewati|
|||C3 ✓|Commit T3|
||W2(B) ✕||Abort T2: 2 < R-TS(B) = 3|
||C2||Dilewati|
|Restart T1|||TS(T1') = 4|
|R1'(A)|||A = (4,0)|
|W1'(A)|||A = (4,4)|
|W1'(C)|||C = (2,4)|
|C1' ✓|||Commit T1'|
||Restart T2||TS(T2') = 5|
||R2'(A)||A = (5,4)|
||R2'(C)||C = (5,4)|
||R2'(B)||B = (5,0)|
||W2'(B)||B = (5,5)|
||C2' ✓||Commit T2'|

## Urutan Final Schedule

Tahap 1 — Schedule awal

```
R1(A); R2(A); R3(B); R2(C); R2(B);
A1; C3; A2;
```

Tahap 2 — Restart transaksi yang abort

```
R1'(A); W1'(A); W1'(C); C1';
R2'(A); R2'(C); R2'(B); W2'(B); C2';
```

Kondisi akhir data:

|Data|(R-TS, W-TS)|
|---|---|
|A|(5,4)|
|B|(5,5)|
|C|(5,4)|

![[Pasted image 20261022230616.png]]

## 1. Informasi soal

Diberikan schedule:

```
R1(X); W2(X); W2(Y); W3(Y);
W1(Y); C1; C2; C3;
```

Timestamp transaksi:

\[ TS(T_1)=1,\quad TS(T_2)=2,\quad TS(T_3)=3 \]

Dalam Validation-Based Protocol, timestamp untuk menentukan urutan serialisasi adalah ValidationTS, bukan R-TS atau W-TS pada setiap data seperti dalam Timestamp Ordering.

Protokol ini menggunakan tiga fase:

1. Read & Execution: transaksi membaca data dan melakukan perhitungan menggunakan variabel lokal.
    
2. Validation: pemeriksaan apakah transaksi dapat di-commit tanpa melanggar serializability.
    
3. Write: perubahan ditulis ke database setelah validasi berhasil.
    

Dalam penyederhanaan pada slide 15, fase validation dan write dianggap berlangsung secara atomik dan tidak saling berselingan.

## 2. Tabel analisis schedule

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(X)|||T1 membaca X, RS(T1) = {X}|
||W2(X)||T2 menulis X. Konflik R1(X) → W2(X), membentuk T1 → T2|
||W2(Y)||T2 menulis Y, WS(T2) = {X,Y}|
|||W3(Y)|Konflik W2(Y) → W3(Y), membentuk T2 → T3|
|W1(Y) ✕|||Konflik W2(Y) → W1(Y), membentuk T2 → T1. Terjadi cycle|
|C1|||Commit T1 tercantum dalam S, tetapi S sudah tidak valid|
||C2||Commit T2 tercantum dalam S|
|||C3|Commit T3 tercantum dalam S|

RS = Read Set, WS = Write Set. Tanda ✕ menyatakan titik ketika kontradiksi serializability menjadi jelas, bukan aturan abort langsung seperti pada Timestamp Ordering.

## 3. Mengapa schedule tidak valid?

Perhatikan dua konflik berikut:

Konflik pertama: R1(X) dan W2(X)

Karena T1 membaca X terlebih dahulu sebelum T2 menulis X, maka urutan serialisasi yang diperlukan adalah:

\[ T_1 \rightarrow T_2 \]

Konflik kedua: W2(Y) dan W1(Y)

Karena T2 menulis Y sebelum T1 menulis Y, maka urutan serialisasi yang diperlukan adalah:

\[ T_2 \rightarrow T_1 \]

Kedua hubungan itu saling bertentangan.

Precedence Graph dari Schedule S

T1 → T2 → T1 membentuk cycle

Selain itu, urutan penulisan pada S adalah T2, T3, lalu T1. Padahal timestamp validasi yang diberikan mengharuskan urutan T1, T2, lalu T3. Dengan asumsi fase validasi dan penulisan atomik pada materi, urutan tersebut juga tidak sesuai.

## 4. Kesimpulan jawaban ujian

Schedule S tidak dapat dihasilkan menggunakan Validation-Based Protocol.

Hal ini disebabkan oleh adanya konflik antara R1(X) dan W2(X) yang menghasilkan hubungan T1 → T2, serta konflik antara W2(Y) dan W1(Y) yang menghasilkan hubungan T2 → T1.

Kedua hubungan tersebut membentuk siklus pada precedence graph sehingga schedule tidak conflict-serializable. Selain itu, urutan penulisan transaksi tidak sesuai dengan urutan validasi yang ditentukan oleh timestamp transaksi.

Oleh karena itu, schedule S tidak valid menurut Validation-Based Protocol pada materi.

Perbedaan penting dari soal sebelumnya: pada Timestamp Ordering, kita langsung memeriksa R-TS dan W-TS untuk menentukan apakah sebuah operasi harus abort. Sedangkan pada Validation-Based Protocol, transaksi menjalankan fase eksekusi terlebih dahulu dan diperiksa melalui fase validasi sebelum perubahan ditulis. Jadi, kita tidak menggunakan tabel `(RTS,WTS)` seperti sebelumnya, melainkan memperhatikan read set, write set, dan urutan validasi transaksi.

![[Pasted image 20261022233536.png]]
## Exercise — Timestamp Ordering Protocol

Diketahui:

`TS(T1) = 1, TS(T2) = 2, TS(T3) = 3, TS(T4) = 4`

Schedule awal:

```
R1(A); R2(B); W1(C); R3(D); R4(E); W3(B);
R2(C); W4(A); W1(D); C1; C2; C3; C4;
```

Notasi: `TS(X) = (R-TS(X), W-TS(X))`, dengan seluruh nilai awal `(0,0)`.

### 1. Tabel penyelesaian

|T1|T2|T3|T4|Aksi / Kejadian|
|---|---|---|---|---|
|R1(A)||||TS(A) = (1,0)|
||R2(B)|||TS(B) = (2,0)|
|W1(C)||||TS(C) = (0,1)|
|||R3(D)||TS(D) = (3,0)|
||||R4(E)|TS(E) = (4,0)|
|||W3(B)||TS(B) = (2,3)|
||R2(C)|||TS(C) = (2,1)|
||||W4(A)|TS(A) = (1,4)|
|W1(D) ✕||||Rollback T1, karena TS(T1) = 1 < R-TS(D) = 3|
|Restart T1'||||Timestamp baru TS(T1') = 5|
|R1'(A)||||TS(A) = (5,4)|
|W1'(C)||||TS(C) = (2,5)|
|W1'(D)||||TS(D) = (3,5)|
|C1' ✓||||Commit T1'|
||C2 ✓|||Commit T2|
|||C3 ✓||Commit T3|
||||C4 ✓|Commit T4|

### 2. Final Schedule

```
R1(A); R2(B); W1(C); R3(D); R4(E);
W3(B); R2(C); W4(A);
A1;
R1'(A); W1'(C); W1'(D);
C1'; C2; C3; C4;
```

### 3. Kondisi Timestamp Akhir

|Data|R-TS|W-TS|TS(Data)|
|---|---|---|---|
|A|5|4|TS(A) = (5,4)|
|B|2|3|TS(B) = (2,3)|
|C|2|5|TS(C) = (2,5)|
|D|3|5|TS(D) = (3,5)|
|E|4|0|TS(E) = (4,0)|

### 4. Kesimpulan

T1 mengalami rollback pada operasi `W1(D)` karena `TS(T1) = 1 < R-TS(D) = 3`. T1 kemudian di-restart dengan timestamp baru 5 dan seluruh operasinya diulang.

Catatan koreksi: Pada jawaban sebelumnya, nilai setelah `R2(C)` tertulis `(0,2)`. Seharusnya `TS(C) = (2,1)`, karena operasi READ memperbarui R-TS, bukan W-TS.

Tabel ini mengikuti pemeriksaan aturan dasar Timestamp Ordering. Ada satu hal tambahan: T2 telah membaca C yang ditulis T1 sebelum T1 rollback. Ini merupakan dirty read, sehingga jika sistem juga mensyaratkan pemulihan yang cascade-free, penanganan rollback T2 perlu dipertimbangkan.

![[Pasted image 20261022233606.png]]

## Exercise — Concurrency Control Protocol

Diketahui:

`S: R1(X); W2(X); W2(Y); W3(Y); W1(Y); C1; C2; C3;`

Timestamp: `T1 = 1, T2 = 2, T3 = 3`

Timestamp awal setiap data: `TS(X) = TS(Y) = (0,0)`

Notasi: `TS(X) = (R-TS(X), W-TS(X))`

## 1. Timestamp Ordering Protocol

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(X)|||TS(X) = (1,0)|
||W2(X)||TS(X) = (1,2)|
||W2(Y)||TS(Y) = (0,2)|
|||W3(Y)|TS(Y) = (0,3)|
|W1(Y) ✕|||Abort T1, karena TS(T1) = 1 < W-TS(Y) = 3|
|C1|||T1 tidak dapat commit|
||C2||Commit T2|
|||C3|Commit T3|

Kesimpulan: Tidak valid.

Operasi `W1(Y)` ditolak karena `TS(T1) < W-TS(Y)`, sehingga T1 harus rollback. Oleh karena itu, schedule S tidak dapat dihasilkan secara persis.

## 2. Timestamp Ordering with Thomas' Write Rule

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(X)|||TS(X) = (1,0)|
||W2(X)||TS(X) = (1,2)|
||W2(Y)||TS(Y) = (0,2)|
|||W3(Y)|TS(Y) = (0,3)|
|W1(Y) — Ignore|||TS(T1) = 1 < W-TS(Y) = 3, maka write diabaikan|
|C1|||Commit T1|
||C2||Commit T2|
|||C3|Commit T3|

Kesimpulan: Valid dengan Thomas' Write Rule.

Operasi `W1(Y)` merupakan obsolete write, sehingga diabaikan tanpa melakukan rollback T1. Semua transaksi tetap dapat commit.

Schedule efektif:

```
R1(X); W2(X); W2(Y); W3(Y); C1; C2; C3;
```

Artinya, seluruh permintaan operasi pada S dapat diproses, tetapi `W1(Y)` tidak benar-benar dieksekusi.

## 3. Validation-Based Protocol

Pada Validation-Based Protocol, validasi menentukan apakah transaksi dapat memasuki fase penulisan. Kita dapat memeriksa konflik dari schedule S.

|T1|T2|T3|Aksi / Kejadian|
|---|---|---|---|
|R1(X)|||T1 membaca X|
||W2(X)||Konflik R1(X) → W2(X), sehingga T1 → T2|
||W2(Y)||T2 menulis Y|
|||W3(Y)|Konflik W2(Y) → W3(Y), sehingga T2 → T3|
|W1(Y) ✕|||Konflik W2(Y) → W1(Y), sehingga T2 → T1|
|C1|||Schedule tidak valid|
||C2||Schedule tidak valid|
|||C3|Schedule tidak valid|

Pemeriksaan konflik:

|Konflik|Hubungan|
|---|---|
|R1(X) → W2(X)|T1 → T2|
|W2(Y) → W3(Y)|T2 → T3|
|W2(Y) → W1(Y)|T2 → T1|
|W3(Y) → W1(Y)|T3 → T1|

Ditemukan cycle:

\[ T_1 \rightarrow T_2 \rightarrow T_1 \]

Kesimpulan: Tidak valid.

Schedule tidak conflict-serializable karena terdapat siklus T1 → T2 → T1. Oleh karena itu, schedule tidak dapat dihasilkan dengan Validation-Based Protocol.

Selain itu, berdasarkan asumsi materi bahwa fase validasi dan penulisan berlangsung secara atomik, urutan penulisan T2 → T3 → T1 tidak sesuai dengan urutan timestamp validasi T1 → T2 → T3.

## Rekapitulasi Jawaban

|Protokol|Hasil|Alasan|
|---|---|---|
|Timestamp Ordering|Tidak valid|W1(Y) menyebabkan abort T1|
|Thomas' Write Rule|Valid*|W1(Y) diabaikan tanpa rollback|
|Validation-Based|Tidak valid|Terdapat cycle T1 → T2 → T1|

*Valid dalam arti seluruh permintaan dapat diproses dan transaksi commit, tetapi write W1(Y) tidak dijalankan, sehingga schedule efektif tidak identik dengan S.

Perbedaan utama: Pada Timestamp Ordering, `W1(Y)` menyebabkan rollback. Pada Thomas' Write Rule, operasi tersebut cukup diabaikan. Sementara itu, Validation-Based Protocol tidak dapat menghasilkan schedule S karena urutan konflik dan penulisannya melanggar ketentuan serialisasi.