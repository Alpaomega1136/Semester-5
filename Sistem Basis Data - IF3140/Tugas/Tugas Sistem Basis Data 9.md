---
title: "Latihan Transaksi Basis Data — 6 Soal"
aliases:
  - "Jawaban 6 Soal Serializability"
tags:
  - basis-data
  - transaksi
  - serializability
  - recoverability
  - concurrency-control
---

# Latihan Transaksi Basis Data — Jawaban Soal 1–6

> [!abstract] Ringkasan
> Catatan ini membahas **conflict serializability**, **view serializability**, **recoverability**, **cascadeless schedules**, masalah konkurensi, dan **isolation level SQL-92**.

## Konsep yang Digunakan

- **`Ri(A)`**: transaksi `Ti` membaca item `A`.
- **`Wi(A)`**: transaksi `Ti` menulis item `A`.
- **`Ci`**: transaksi `Ti` melakukan *commit*.
- **Conflict serializable**: *precedence graph* tidak memiliki siklus (*cycle*). Dua operasi berbeda transaksi berkonflik apabila mengakses item sama dan setidaknya satu operasi adalah `write`.
- **View serializable**: ada suatu urutan serial yang mempertahankan sumber pembacaan (*reads-from*), pembacaan nilai awal, dan transaksi yang melakukan penulisan terakhir untuk setiap item. Setiap conflict-serializable schedule juga view-serializable, tetapi kebalikannya tidak selalu benar.
- **Recoverable**: apabila `Tj` membaca nilai yang ditulis `Ti`, `Tj` boleh *commit* hanya **setelah** `Ti` *commit*.
- **Cascadeless**: sebuah transaksi hanya boleh membaca nilai tulisan transaksi lain **setelah** penulis melakukan *commit*. Cascadeless selalu recoverable, tetapi recoverable belum tentu cascadeless.

> [!tip] Cara mengerjakan
> 1. Cari pasangan operasi *read–write*, *write–read*, atau *write–write* pada **item yang sama** dari transaksi berbeda.
> 2. Buat panah dari transaksi yang operasinya lebih dahulu ke transaksi yang operasinya kemudian. **Cycle → tidak conflict-serializable**.
> 3. Untuk **recoverable**, cari siapa membaca tulisan siapa, lalu periksa **urutan commit**.
> 4. Untuk **cascadeless**, periksa apakah ada pembacaan hasil penulisan transaksi lain **sebelum commit** (*dirty read*).

## Ringkasan Jawaban

| Soal | Conflict serializable | Recoverable | Cascadeless | Catatan |
|:---:|:---:|:---:|:---:|---|
| 1 | ❌ | ❌ | ❌ | Ada cycle dan dirty read; pembaca commit sebelum penulis. |
| 2 | ✅ | ✅ | ✅ | Ekuivalen dengan serial `T3 → T1 → T2`. |
| 3 | ✅ | ❌ | ❌ | Graph acyclic, tetapi `T2` membaca tulisan `T3` sebelum commit dan `C2 < C3`. |
| 4 | ❌ | ✅ | ❌ | **View-serializable ✅**, tetapi **bukan conflict-serializable**. |
| 5 | — | — | — | **Pilihan 4:** (1), (2), dan (4). |
| 6 | — | — | — | **Pilihan 1** adalah pernyataan **yang salah**. |

---

## Soal 1 — Cycle, Unrecoverable, dan Dirty Read

### Schedule

```text
R1(X); R3(Y); R3(X); W3(Y); R2(Y); R1(Y);
W3(X); R2(X); C1; C2; C3;
```

### A. Serializable?

**Tidak conflict-serializable.** Konflik yang terjadi:

| Item | Operasi konflik | Edge |
|---|---|---|
| `X` | `R1(X)` sebelum `W3(X)` | `T1 → T3` |
| `Y` | `W3(Y)` sebelum `R1(Y)` | `T3 → T1` |
| `Y` | `W3(Y)` sebelum `R2(Y)` | `T3 → T2` |
| `X` | `W3(X)` sebelum `R2(X)` | `T3 → T2` |

```mermaid
flowchart LR
    T1((T1)) --> T3((T3))
    T3 --> T1
    T3 --> T2((T2))
```

Karena terdapat **cycle `T1 → T3 → T1`**, schedule **tidak conflict-serializable**. Schedule ini juga **tidak view-serializable**: `R1(X)` harus melihat nilai awal `X` (sehingga `T1` mendahului `T3`), tetapi `R1(Y)` membaca nilai tulisan `T3` (sehingga `T3` mendahului `T1`); keduanya tidak dapat dipenuhi dalam urutan serial yang sama.

### B. Recoverable?

**Tidak.** `R1(Y)` membaca hasil `W3(Y)`, sementara `R2(Y)` membaca hasil `W3(Y)` dan `R2(X)` membaca hasil `W3(X)`. Namun urutan *commit* ialah:

```text
C1 → C2 → C3
```

`T1` dan `T2` sudah commit **sebelum** `T3`, padahal keduanya bergantung pada tulisan `T3`. Syarat recoverability dilanggar.

### C. Cascadeless?

**Tidak.** `R2(Y)`, `R1(Y)`, dan `R2(X)` membaca hasil penulisan `T3` **sebelum `C3`**. Ini merupakan **dirty read**.

> [!success] Jawaban soal 1
> **Tidak conflict-serializable, tidak recoverable, dan tidak cascadeless.**

---

## Soal 2 — Serializable, Recoverable, Cascadeless

### Schedule

```text
R1(X); R2(Z); R1(Z); R3(X); R3(Y); W1(X);
C1; W3(Y); C3; R2(Y); W2(Z); W2(Y); C2;
```

### A. Serializable?

**Ya, conflict-serializable.** Konflik:

| Item | Operasi konflik | Edge |
|---|---|---|
| `X` | `R3(X)` sebelum `W1(X)` | `T3 → T1` |
| `Z` | `R1(Z)` sebelum `W2(Z)` | `T1 → T2` |
| `Y` | `W3(Y)` sebelum `R2(Y)` | `T3 → T2` |
| `Y` | `W3(Y)` sebelum `W2(Y)` | `T3 → T2` |

```mermaid
flowchart LR
    T3((T3)) --> T1((T1))
    T1 --> T2((T2))
    T3 --> T2
```

Graph **tidak memiliki cycle**. Satu urutan serial yang ekuivalen adalah:

$$T3\rightarrow T1\rightarrow T2$$

### B. Recoverable?

**Ya.** `T2` membaca `Y` hasil tulisan `T3`, tetapi `C3` terjadi **sebelum** `R2(Y)` maupun `C2`. Dengan demikian, transaksi pembaca tidak commit mendahului penulisnya.

### C. Cascadeless?

**Ya.** Tidak ada transaksi yang membaca tulisan transaksi lain sebelum penulis commit. Khususnya, `R2(Y)` terjadi **setelah `C3`**.

> [!success] Jawaban soal 2
> **Conflict-serializable, recoverable, dan cascadeless.** Urutan serial ekuivalennya `T3 → T1 → T2`.

---

## Soal 3 — Serializable tetapi Tidak Recoverable

### Schedule

```text
R1(X); R2(Z); R1(Z); R3(X); R3(Y); W1(X);
W3(Y); R2(Y); W2(Z); W2(Y); C1; C2; C3;
```

### A. Serializable?

**Ya, conflict-serializable.** Konfliknya:

| Item | Operasi konflik | Edge |
|---|---|---|
| `X` | `R3(X)` sebelum `W1(X)` | `T3 → T1` |
| `Z` | `R1(Z)` sebelum `W2(Z)` | `T1 → T2` |
| `Y` | `W3(Y)` sebelum `R2(Y)` | `T3 → T2` |
| `Y` | `W3(Y)` sebelum `W2(Y)` | `T3 → T2` |

```mermaid
flowchart LR
    T3((T3)) --> T1((T1))
    T1 --> T2((T2))
    T3 --> T2
```

Tidak ada cycle, sehingga schedule ekuivalen dengan urutan serial:

$$T3\rightarrow T1\rightarrow T2$$

### B. Recoverable?

**Tidak.** `T2` membaca `Y` hasil `W3(Y)` pada `R2(Y)` **sebelum `T3` commit**. Selanjutnya urutan commit adalah:

```text
C1 → C2 → C3
```

Karena **`C2` mendahului `C3`**, `T2` sudah commit sebelum transaksi yang menjadi sumber bacaannya (`T3`) commit.

### C. Cascadeless?

**Tidak.** `R2(Y)` terjadi sesudah `W3(Y)` tetapi **sebelum `C3`**, sehingga ada dirty read.

> [!important] Pelajaran penting
> **Serializable tidak otomatis berarti recoverable ataupun cascadeless.** Serializability dan recoverability memeriksa sifat yang berbeda.

> [!success] Jawaban soal 3
> **Conflict-serializable, tidak recoverable, dan tidak cascadeless.**

---

## Soal 4 — Perbedaan Conflict dan View Serializability

### Schedule

```text
R1(Z); W1(Y); R2(Y); W2(X); W1(X); W2(X); C1; C2;
```

### A. Serializable?

**Tidak conflict-serializable.** Konflik:

| Item | Operasi konflik | Edge |
|---|---|---|
| `Y` | `W1(Y)` sebelum `R2(Y)` | `T1 → T2` |
| `X` | `W2(X)` pertama sebelum `W1(X)` | `T2 → T1` |
| `X` | `W1(X)` sebelum `W2(X)` terakhir | `T1 → T2` |

```mermaid
flowchart LR
    T1((T1)) --> T2((T2))
    T2 --> T1
```

Ada cycle **`T1 → T2 → T1`**, sehingga schedule **bukan conflict-serializable**.

**Akan tetapi, schedule ini view-serializable.** Urutan serial **`T1 → T2`** mempertahankan:

1. `R1(Z)` membaca nilai awal `Z` (tidak ada penulisan `Z`).
2. `R2(Y)` membaca nilai yang ditulis `T1` melalui `W1(Y)`.
3. Penulis terakhir `Y` tetap `T1`.
4. Penulis terakhir `X` tetap `T2`.

Operasi penulisan `X` pada kedua transaksi adalah **blind writes** karena tidak ada `read(X)` sebelumnya di dalam transaksi tersebut. Karena itu, schedule dapat *view-serializable* meskipun conflict graph memiliki cycle.

> [!warning] Untuk menjawab di kelas
> Jika istilah **serializable** dalam soal dipakai sebagai singkatan **conflict-serializable** dan diuji dengan precedence graph, jawab **Tidak**. Namun jika *serializable* mencakup **view serializability**, jawab **Ya (view-serializable)**. Sebutkan pembedaan ini agar analisis tepat.

### B. Recoverable?

**Ya.** `R2(Y)` membaca hasil `W1(Y)` sebelum `T1` commit, tetapi **`C1` terjadi sebelum `C2`**. Artinya, transaksi pembaca (`T2`) baru commit setelah transaksi penulis (`T1`) commit.

### C. Cascadeless?

**Tidak.** `R2(Y)` membaca hasil `W1(Y)` **sebelum `C1`**. Terdapat dirty read.

> [!success] Jawaban soal 4
> **Tidak conflict-serializable (tetapi view-serializable), recoverable, dan tidak cascadeless.**

---

## Soal 5 — Masalah Tanpa Concurrency Control

### Soal

Diberikan empat kemungkinan masalah ketika transaksi berjalan secara konkurens:

1. *Dirty read*
2. *Lost update*
3. *Transaction failure*
4. *Inconsistent database state*

Jika dua transaksi mengubah item data yang sama tanpa mekanisme **concurrency control**, masalah yang bisa muncul adalah yang mana?

### Jawaban

**Pilihan ke-4: (1), (2), dan (4).**

| Masalah | Penjelasan |
|---|---|
| **(1) Dirty read** | Transaksi membaca data yang diubah transaksi lain tetapi belum commit. Jika penulis rollback, data yang dibaca tidak valid. |
| **(2) Lost update** | Dua transaksi memperbarui data yang sama; salah satu hasil pembaruan tertimpa sehingga perubahan sebelumnya hilang. |
| **(3) Transaction failure** | Transaksi dapat gagal karena berbagai sebab, termasuk gangguan sistem atau kesalahan aplikasi. Kegagalan itu sendiri **bukan anomali spesifik** akibat ketiadaan kontrol konkurensi. |
| **(4) Inconsistent database state** | Interleaving yang tidak dikendalikan dapat membuat aturan integritas atau aturan bisnis yang seharusnya terjaga menjadi dilanggar. |

> [!success] Jawaban soal 5
> **(1), (2), dan (4)** — opsi **ke-4**.

---

## Soal 6 — Isolation Level SQL-92 (Pernyataan yang Salah)

### Soal

Pilih pernyataan **yang tidak benar** tentang isolation level:

1. **Serializable:** seluruh transaksi dijalankan secara serial untuk memastikan isolation.
2. **Repeatable Read:** hanya data committed dapat dibaca dan pembacaan ulang sebuah item bernilai sama; phantom dapat terjadi.
3. **Read Committed:** hanya data committed dapat dibaca, tetapi pembacaan berulang dapat menghasilkan nilai berbeda.
4. **Read Uncommitted:** data belum committed boleh dibaca.

### Jawaban

**Pilihan ke-1** adalah pernyataan **yang salah**.

Isolation level **Serializable** tidak berarti DBMS harus **mengeksekusi semua transaksi secara fisik satu per satu**. Transaksi boleh dijalankan secara concurrent **selama efek hasilnya setara dengan eksekusi serial yang sah**.

Tiga pernyataan lain sesuai dengan deskripsi klasik SQL-92:

| Isolation level | Dirty read | Non-repeatable read | Phantom read |
|---|:---:|:---:|:---:|
| Read Uncommitted | Bisa | Bisa | Bisa |
| Read Committed | Dicegah | Bisa | Bisa |
| Repeatable Read | Dicegah | Dicegah | Bisa |
| Serializable | Dicegah | Dicegah | Dicegah |

*Catatan: tabel menunjukkan fenomena yang diizinkan/dicegah dalam definisi umum SQL-92; implementasi DBMS tertentu bisa memberikan jaminan tambahan.*

> [!success] Jawaban soal 6
> **Pilihan ke-1**. Serializable menuntut **hasil yang ekuivalen dengan serial**, bukan keharusan **eksekusi fisik serial**.

---

## Poin Penting untuk Ujian

> [!note] Ingat perbedaan berikut
> - **Conflict serializability** → periksa *cycle* dalam precedence graph.
> - **View serializability** → periksa sumber pembacaan dan *final write*; bisa berlaku pada schedule yang tidak conflict-serializable karena adanya *blind write*.
> - **Recoverable** → transaksi yang membaca hasil transaksi lain harus **commit belakangan** dibanding penulisnya.
> - **Cascadeless** → transaksi **tidak boleh membaca tulisan yang belum committed**.
> - **Serializable ≠ selalu dijalankan fisik serial**.

Hubungan sifat recovery:

$$\text{Cascadeless}\;\Longrightarrow\;\text{Recoverable}$$

Tetapi arah sebaliknya **tidak selalu berlaku** (lihat **Soal 4**).
