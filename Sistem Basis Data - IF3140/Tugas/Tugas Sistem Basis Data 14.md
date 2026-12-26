![[Pasted image 20261029122112.png]]

## 1. Aturan log berdasarkan materi

Berdasarkan slide 12 dan 23, terdapat empat bentuk log yang perlu digunakan.

|Jenis kejadian|Bentuk log|Keterangan|
|---|---|---|
|Transaksi dimulai|`<Ti start>`|Dicatat sebelum instruksi pertama|
|WRITE|`<Ti, X, V1, V2>`|V1 nilai lama, V2 nilai baru|
|COMMIT|`<Ti commit>`|Transaksi selesai dengan sukses|
|ABORT|`<Ti abort>`|Dicatat setelah rollback selesai|
|UNDO|`<Ti, X, V1>`|Compensation log untuk memulihkan nilai lama|

Operasi READ tidak menghasilkan log perubahan data dalam format yang digunakan materi ini. Ketika transaksi melakukan rollback, DBMS membaca log secara mundur, mengembalikan nilai lama, mencatat compensation log, lalu mencatat abort.


## 2. Schedule dan kondisi awal

Schedule soal:

```
R1(A); R2(B); R3(C); R1(B); R2(D); R3(A);
W2(D); A2; W3(C); C3; W1(A); C1;
R2(B); R2(D); W2(D); W2(A); C2;
```

Nilai awal database:

|Data|Nilai|
|---|---|
|A|A0|
|B|B0|
|C|C0|
|D|D0|

Setiap WRITE menaikkan indeks nilai data sebanyak satu, misalnya `D0 → D1` atau `A1 → A2`.

Pada soal terdapat dua eksekusi T2: eksekusi pertama berakhir dengan abort, sedangkan eksekusi setelah abort merupakan percobaan ulang. Agar log tidak ambigu, kita menyebut percobaan kedua sebagai T2'.

## 3. Tabel penyelesaian berdasarkan urutan schedule

|T1|T2|T3|Log yang dihasilkan / Kejadian|
|---|---|---|---|
|R1(A)|||`<T1 start>`, membaca A0|
||R2(B)||`<T2 start>`, membaca B0|
|||R3(C)|`<T3 start>`, membaca C0|
|R1(B)|||Membaca B0, tidak ada log baru|
||R2(D)||Membaca D0, tidak ada log baru|
|||R3(A)|Membaca A0, tidak ada log baru|
||W2(D)||`<T2, D, D0, D1>`|
||A2 — Abort||UNDO D1 → D0, catat `<T2, D, D0>`, lalu `<T2 abort>`|
|||W3(C)|`<T3, C, C0, C1>`|
|||C3 — Commit|`<T3 commit>`|
|W1(A)|||`<T1, A, A0, A1>`|
|C1 — Commit|||`<T1 commit>`|
||R2(B)||Restart T2 sebagai T2', catat `<T2' start>`, membaca B0|
||R2(D)||Membaca D0 setelah rollback|
||W2(D)||`<T2', D, D0, D1>`|
||W2(A)||`<T2', A, A1, A2>`|
||C2 — Commit||`<T2' commit>`|

## 4. Isi log akhir secara keseluruhan

Berikut adalah jawaban utama yang diminta soal, berupa urutan lengkap log.

Final Log

Salin

```
<T1 start>
<T2 start>
<T3 start>
<T2, D, D0, D1>
<T2, D, D0>
<T2 abort>
<T3, C, C0, C1>
<T3 commit>
<T1, A, A0, A1>
<T1 commit>
<T2' start>
<T2', D, D0, D1>
<T2', A, A1, A2>
<T2' commit>
```

## 5. Penjelasan khusus untuk proses rollback T2

Bagian paling penting dari soal ini adalah operasi:

`W2(D); A2;`

Pertama, T2 melakukan WRITE terhadap D:

\[ D0 \rightarrow D1 \]

Sehingga dicatat:

`<T2, D, D0, D1>`

Kemudian terdapat instruksi `A2`, yang berarti T2 dibatalkan. DBMS melakukan UNDO untuk mengembalikan D ke nilai sebelumnya.

\[ D1 \xrightarrow{UNDO} D0 \]

Saat mengembalikan nilai tersebut, DBMS membuat Compensation Log Record (CLR):

`<T2, D, D0>`

Setelah proses UNDO selesai, DBMS mencatat:

`<T2 abort>`

Format ini mengikuti algoritma rollback pada slide 17 dan 23: perubahan dibatalkan dari log paling akhir menuju awal transaksi, dan setiap pemulihan nilai dicatat kembali dalam log.

1793247173017_IF3140-2026-W10_1-Recovery-System.pdf

Mengapa saat T2 dijalankan ulang, WRITE terhadap D tetap menghasilkan D1? Karena WRITE sebelumnya sudah di-rollback. Jadi, D kembali menjadi D0, bukan tetap D1.

## 6. Kondisi akhir database

|Data|Nilai awal|Perubahan|Nilai akhir|
|---|---|---|---|
|A|A0|T1: A0 → A1, T2': A1 → A2|A2|
|B|B0|Tidak terdapat WRITE|B0|
|C|C0|T3: C0 → C1|C1|
|D|D0|T2: D0 → D1 → D0 (rollback), T2': D0 → D1|D1|

Status setiap transaksi:

|Transaksi|Status akhir|
|---|---|
|T1|Commit|
|T2 (percobaan pertama)|Abort|
|T3|Commit|
|T2' (percobaan ulang)|Commit|

Kesimpulan: Log terdiri dari catatan START, WRITE, UNDO, ABORT, dan COMMIT sesuai urutan kejadian. T2 mengalami abort sehingga perubahan D1 dibatalkan menjadi D0 dan dicatat melalui compensation log. Setelah dijalankan ulang, T2 berhasil commit. Nilai akhir database adalah A2, B0, C1, dan D1.