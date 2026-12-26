![[Pasted image 20261030080634.png]]
## 1. Menentukan kondisi saat checkpoint dan system failure

Schedule yang diberikan:

```
R1(A); R2(B); R3(C); R1(B); R2(D); R3(A);
W2(D); A2; W3(C); C3; W1(A); C1;
R2(B); R2(D); W2(D); W2(A); C2;
```

Terdapat dua kejadian penting:

- Checkpoint terjadi tepat setelah T2 selesai rollback.
    
- System failure terjadi tepat sebelum T2 yang dijalankan ulang melakukan commit.
    

Posisi Checkpoint dan System Failure

SEBELUM CHECKPOINT

R1(A); R2(B); R3(C); R1(B); R2(D); R3(A); W2(D); A2;

CHECKPOINT — {T1, T3}

SETELAH CHECKPOINT

W3(C); C3; W1(A); C1; R2(B); R2(D); W2(D); W2(A);

SYSTEM FAILURE — Sebelum C2

Saat checkpoint, transaksi T1 dan T3 masih aktif, sedangkan T2 sudah abort.

\[ L=\{T1,T3\} \]

Dengan demikian, checkpoint yang dicatat:

`<checkpoint {T1, T3}>`

## 2. Proses Recovery Setelah Sistem Pulih

Berdasarkan slide 24–26, recovery terdiri dari dua fase:

- REDO: Mengulang perubahan dari log setelah checkpoint, termasuk perubahan transaksi yang belum commit.
    
- UNDO: Membatalkan perubahan transaksi yang masih belum selesai saat system failure.
    

### A. REDO Phase

Mulai dari checkpoint dengan `Undo-List = {T1, T3}`.

|Log|Undo-List|Aksi / Kejadian|
|---|---|---|
|`<checkpoint {T1,T3}>`|{T1,T3}|Kondisi awal recovery|
|`<T3, C, C0, C1>`|{T1,T3}|REDO C = C1|
|`<T3 commit>`|{T1}|T3 selesai, hapus dari Undo-List|
|`<T1, A, A0, A1>`|{T1}|REDO A = A1|
|`<T1 commit>`|∅|T1 selesai, hapus dari Undo-List|
|`<T2' start>`|{T2'}|Transaksi T2 yang diulang belum commit|
|`<T2', D, D0, D1>`|{T2'}|REDO D = D1|
|`<T2', A, A1, A2>`|{T2'}|REDO A = A2|

Setelah REDO selesai:

\[ Undo\text{-}List=\{T2'\} \]

T1 dan T3 tidak perlu di-UNDO karena sudah commit. Namun, T2' harus di-UNDO karena system failure terjadi sebelum commit.

### B. UNDO Phase

UNDO dilakukan dengan membaca log secara terbalik, mulai dari perubahan terakhir T2'.

|Urutan|Operasi|Aksi / Kejadian|
|---|---|---|
|1|`<T2', A, A1, A2>`|UNDO A2 → A1|
|2|`<T2', A, A1>`|Compensation log untuk pemulihan A|
|3|`<T2', D, D0, D1>`|UNDO D1 → D0|
|4|`<T2', D, D0>`|Compensation log untuk pemulihan D|
|5|`<T2' abort>`|Rollback selesai, T2' abort|

Setelah UNDO:

\[ Undo\text{-}List=\varnothing \]

Proses recovery selesai, karena tidak ada lagi transaksi yang perlu di-UNDO.

## 3. Isi Log Final Setelah Recovery

Berikut seluruh log, mulai dari eksekusi awal hingga proses recovery selesai.

Final Log

Salin

```
<T1 start>
<T2 start>
<T3 start>
<T2, D, D0, D1>
<T2, D, D0>
<T2 abort>

<checkpoint {T1, T3}>

<T3, C, C0, C1>
<T3 commit>
<T1, A, A0, A1>
<T1 commit>
<T2' start>
<T2', D, D0, D1>
<T2', A, A1, A2>

<T2', A, A1>
<T2', D, D0>
<T2' abort>
```

T2' digunakan untuk membedakan eksekusi ulang dari T2 pertama yang sudah abort. Baris kosong hanya memisahkan fase log, bukan record tambahan. REDO tidak menghasilkan log baru pada algoritma materi; dua compensation log dan record abort di bagian akhir dihasilkan oleh UNDO.

## 4. Kondisi Akhir Database

|Data|Nilai awal|Nilai setelah REDO|Nilai setelah UNDO|
|---|---|---|---|
|A|A0|A2|A1|
|B|B0|B0|B0|
|C|C0|C1|C1|
|D|D0|D1|D0|

Status transaksi setelah recovery:

|Transaksi|Status|
|---|---|
|T1|COMMIT|
|T2 (eksekusi pertama)|ABORT|
|T3|COMMIT|
|T2' (eksekusi ulang)|ABORT karena system failure|

## 5. Kesimpulan

Pada saat checkpoint, transaksi T1 dan T3 masih aktif sehingga dicatat `<checkpoint {T1,T3}>`. Ketika system failure terjadi, T1 dan T3 sudah commit, sedangkan T2' belum commit.

Saat sistem pulih, DBMS melakukan REDO terhadap perubahan setelah checkpoint, kemudian UNDO terhadap T2' dengan mengembalikan A2 menjadi A1 dan D1 menjadi D0. Hasil pembatalan dicatat menggunakan compensation log records, kemudian `<T2' abort>` ditambahkan.

Nilai akhir database setelah recovery:

\[ \boxed{A=A1,\quad B=B0,\quad C=C1,\quad D=D0} \]

Jawaban ini mengikuti algoritma recovery pada slide 23–26 materi IF3140, yang menggunakan REDO dan UNDO serta compensation log untuk transaksi yang dibatalkan.

1793247173017_IF3140-2026-W10_1-Recovery-System.pdf

1793247173017_IF3140-2026-W10_1-Recovery-System.pdf