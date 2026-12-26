1.![[Pasted image 20261008212404.png]]
2.
![[Pasted image 20261008213548.png]]

3.![[Pasted image 20261008215005.png]]4. 
![[Pasted image 20261008215821.png]]5. 
![[Pasted image 20261008222611.png]]6. 
![[Pasted image 20261008224624.png]]

---

# Kumpulan Soal dan Jawaban — Two-Phase Locking (2PL) dan Deadlock

> [!abstract] Cakupan
> Enam soal yang dibahas: penempatan lock 2PL, legalitas schedule, automatic lock acquisition, Wait-Die dan Wound-Wait, blocking dan antrean transaksi, serta deadlock detection/recovery/prevention.

## Ringkasan konsep

| Notasi | Makna |
|---|---|
| `Ri(X)` | Transaksi $T_i$ membaca item $X$ |
| `Wi(X)` | Transaksi $T_i$ menulis item $X$ |
| `Ci` | Transaksi $T_i$ melakukan *commit* |
| `SLi(X)` / `lock-Si(X)` | $T_i$ mengambil *shared lock* pada $X$ |
| `XLi(X)` / `lock-Xi(X)` | $T_i$ mengambil *exclusive lock* pada $X$ |
| `ULi(X)` | $T_i$ melepaskan lock pada $X$ |
| `ABORTi` | $T_i$ dibatalkan (*rollback*) |

- **Shared lock (S)**: untuk membaca; kompatibel dengan S-lock transaksi lain.
- **Exclusive lock (X)**: untuk menulis; tidak kompatibel dengan S-lock atau X-lock milik transaksi lain pada item yang sama.
- **Two-Phase Locking (2PL)**: setiap transaksi melewati **growing phase** (boleh mengambil lock, belum boleh melepas lock), lalu **shrinking phase** (boleh melepas lock, tidak boleh mengambil lock baru). Peningkatan S-lock ke X-lock harus dilakukan saat *growing phase*.
- **Strict 2PL**: X-lock dipertahankan sampai commit/abort. Pada contoh yang menggunakan commit dan pelepasan lock otomatis, digunakan perilaku ini jika disebutkan.
- **Wait-for graph**: simpul adalah transaksi; panah `T1 --> T2` berarti T1 sedang menunggu lock yang dipegang T2. Adanya siklus menunjukkan *deadlock*.
- **Wait-Die**: peminta **lebih tua** boleh *wait*; peminta **lebih muda** harus *abort* (*die*).
- **Wound-Wait**: peminta **lebih tua** meng-*abort* pemegang lock yang lebih muda (*wound*); peminta **lebih muda** harus *wait*.

> [!important] Membaca timestamp
> Nilai timestamp **lebih kecil = transaksi lebih tua**. Jika soal tidak memberikan timestamp, contoh Wait-Die/Wound-Wait harus menyatakan asumsi urutan umur transaksi.

---

## Soal 1 — Tambahkan Lock/Unlock dan Periksa Deadlock

### Soal

Diberikan dua transaksi:

**T1**
```text
read(A)
read(B)
B := B + 0.1 * A
write(B)
```

**T2**
```text
read(B)
read(A)
A := A - 0.05 * B
write(A)
```

1. Tambahkan instruksi `lock` dan `unlock` agar kedua transaksi mengikuti protokol 2PL.
2. Apakah eksekusi kedua transaksi dapat mengakibatkan *deadlock*?

### Jawaban 1 — Lock dan unlock dengan 2PL

**Transaksi T1**
```text
SL1(A)
R1(A)
XL1(B)
R1(B)
B := B + 0.1 * A
W1(B)
UL1(A)
UL1(B)
```

**Transaksi T2**
```text
SL2(B)
R2(B)
XL2(A)
R2(A)
A := A - 0.05 * B
W2(A)
UL2(B)
UL2(A)
```

T1 hanya membaca A tetapi mengubah B, sehingga membutuhkan S-lock pada A dan X-lock pada B. T2 hanya membaca B tetapi mengubah A, sehingga membutuhkan S-lock pada B dan X-lock pada A. Kedua transaksi mendapatkan semua lock sebelum melepaskan lock pertama, sehingga **memenuhi 2PL**.

### Jawaban 2 — Deadlock mungkin terjadi

Salah satu urutan interleaving:

```text
SL1(A); R1(A);
SL2(B); R2(B);
XL1(B);         -- T1 BLOCKED: B dikunci S oleh T2
XL2(A);         -- T2 BLOCKED: A dikunci S oleh T1
```

```mermaid
flowchart LR
    T1((T1)) -->|menunggu B| T2((T2))
    T2 -->|menunggu A| T1
```

**Kesimpulan:** **Ya, deadlock mungkin terjadi.** T1 menunggu B milik T2, sedangkan T2 menunggu A milik T1. 2PL menjamin *conflict serializability* untuk schedule yang dihasilkan, tetapi **tidak otomatis mencegah deadlock**.

---

## Soal 2 — Apakah Schedule Legal di Bawah 2PL?

### Soal

> Is the following schedule a two-phase locking (2PL) schedule (legal under 2PL protocol)? Explain.

```text
R1(A); R2(A); R3(B); W1(A); R2(C); R2(B); W2(B); W1(C);
```

### Jawaban

**Ya, schedule tersebut legal di bawah 2PL** karena ada cara menempatkan pemberian dan pelepasan lock tanpa mengubah urutan operasi baca/tulisnya.

Salah satu penempatan lock yang valid:

```text
SL1(A); R1(A);
SL2(A); R2(A);
SL3(B); R3(B); UL3(B);
SL2(C); XL2(B); UL2(A);
XL1(A); W1(A);            -- upgrade SL1(A) -> XL1(A)
R2(C); UL2(C);
R2(B); W2(B); UL2(B);
XL1(C); W1(C);
UL1(A); UL1(C);
```

**Penjelasan:**

- T3 melepaskan S-lock pada B setelah selesai membaca B, sehingga T2 dapat memperoleh X-lock pada B.
- T2 memperoleh lock pada A, C, dan B **sebelum** melepaskan lock pada A. Dengan demikian, saat T2 memasuki *shrinking phase*, T2 tidak lagi meminta lock baru.
- T1 meningkatkan S-lock pada A menjadi X-lock setelah T2 melepaskan S-lock pada A. T1 baru melepaskan lock setelah memperoleh X-lock pada C dan menyelesaikan operasi terakhir.
- Urutan operasi `R1(A), R2(A), R3(B), W1(A), R2(C), R2(B), W2(B), W1(C)` tetap sama persis.

> [!tip] Inti jawaban
> Lock boleh diminta **lebih awal** daripada operasi data yang memerlukannya, selama tidak melanggar konflik lock dan aturan growing/shrinking. Itulah yang membuat schedule ini legal.

---

## Soal 3 — Final Schedule dengan Automatic Lock Acquisition

### Soal

> Instructions from T1, T2, and T3 arrive in the following order. What is the final schedule if two-phase locking with automatic acquisition of locks is implemented by the CC Manager?

```text
R1(A); R2(A); R3(B); W1(A); R2(C); R2(B); C3; W2(B); C2; W1(C); C1;
```

### Jawaban

T1 dan T2 pada mulanya sama-sama membaca A sehingga masing-masing bisa memperoleh S-lock. Ketika T1 ingin menulis A, T1 perlu **upgrade** ke X-lock; hal itu belum mungkin karena T2 masih memegang S-lock pada A. T1 harus **menunggu**. T2 tetap bisa berjalan hingga commit.

| Urutan kedatangan | Operasi | Hasil |
|---|---|---|
| 1 | `R1(A)` | T1 memperoleh S-lock(A), lalu membaca A |
| 2 | `R2(A)` | T2 memperoleh S-lock(A), lalu membaca A |
| 3 | `R3(B)` | T3 memperoleh S-lock(B), lalu membaca B |
| 4 | `W1(A)` | **T1 blocked**, menunggu X-lock(A) karena T2 memegang S-lock(A) |
| 5 | `R2(C)` | T2 memperoleh S-lock(C), lalu membaca C |
| 6 | `R2(B)` | T2 memperoleh S-lock(B), lalu membaca B |
| 7 | `C3` | T3 commit dan melepaskan S-lock(B) |
| 8 | `W2(B)` | T2 upgrade menjadi X-lock(B), lalu menulis B |
| 9 | `C2` | T2 commit dan melepaskan lock pada A, B, C |
| 10 | `W1(A)` | T1 memperoleh upgrade X-lock(A), lalu menulis A |
| 11 | `W1(C)` | T1 memperoleh X-lock(C), lalu menulis C |
| 12 | `C1` | T1 commit dan melepaskan lock |

**Final schedule (hanya operasi R/W/C):**

```text
R1(A); R2(A); R3(B); R2(C); R2(B); C3; W2(B); C2; W1(A); W1(C); C1;
```

**Kesimpulan:** Hanya T1 yang sempat mengalami *blocking*. T1 kembali berjalan setelah T2 commit dan lock pada A dilepaskan. Tidak ada deadlock.

---

## Soal 4 — Final Schedule dengan Wait-Die dan Wound-Wait

### Soal

> Instructions from T1, T2, and T3 arrive in the following order. What is the final schedule if two-phase locking with automatic acquisition of locks and (1) wait-die deadlock prevention, (2) wound-wait deadlock prevention is implemented by the CC Manager?
>
> Assume that Timestamp (T1, T2, T3) = (1, 2, 3).

```text
R1(A); R2(A); R3(B); W1(A); R2(C); R2(B); C3; W2(B); C2; W1(C); C1;
```

Urutan usia: **T1 (1) lebih tua daripada T2 (2), dan T2 lebih tua daripada T3 (3).**

### Jawaban 1 — Wait-Die

Saat `W1(A)`, T1 meminta X-lock(A), sedangkan T2 masih memegang S-lock(A). Karena **T1 lebih tua daripada T2**, Wait-Die mengizinkan T1 **menunggu**. T2 menyelesaikan transaksinya, lalu T1 melanjutkan.

**Final schedule:**

```text
R1(A); R2(A); R3(B); R2(C); R2(B); C3; W2(B); C2; W1(A); W1(C); C1;
```

Tidak ada abort pada skenario ini.

### Jawaban 2 — Wound-Wait

Saat `W1(A)`, T1 (lebih tua) meminta lock yang dipegang T2 (lebih muda). Dengan Wound-Wait, **T2 di-abort** dan lock-nya dilepaskan; kemudian T1 dapat menulis A. Operasi T2 yang telah dibatalkan harus dieksekusi ulang sejak awal ketika T2 di-restart.

**Salah satu final schedule yang valid**, dengan asumsi T2 di-restart setelah C1:

```text
R1(A); R2(A); R3(B); ABORT2; W1(A); C3; W1(C); C1;
RESTART2; R2(A); R2(C); R2(B); W2(B); C2;
```

> [!warning] Asumsi restart
> Soal tidak menetapkan kapan transaksi yang di-abort harus di-restart. Jadi, urutan Wound-Wait **tidak selalu tunggal**. Contoh di atas mengasumsikan CC Manager menjadwalkan restart T2 setelah T1 commit. T2 yang di-restart tetap menggunakan timestamp asal (2).

**Perbandingan:** Wait-Die membuat T1 menunggu; Wound-Wait membuat T2 rollback lalu restart.

---

## Soal 5 — Menyusun Schedule 2PL yang Memuat SL, XL, dan UL

### Soal

Diberikan urutan kedatangan instruksi dari tiga transaksi:

```text
R1(X); W2(X); W2(Y); W3(Y); W1(X); C1; C2; C3;
```

Tentukan schedule yang dihasilkan menggunakan **two-phase locking**. Schedule harus memuat:

1. Pemberian lock (`SL` atau `XL`).
2. Eksekusi operasi (`R`, `W`, atau `C`).
3. Pembebasan lock (`UL`).
4. Penjelasan *blocking* dan antrean.

**Aturan khusus soal:** Lock diminta pada akses pertama terhadap suatu item dan jenisnya dipilih berdasarkan kebutuhan seluruh transaksi terhadap item itu: gunakan X-lock apabila item akan diubah, atau S-lock apabila hanya dibaca. Saat transaksi blocked, operasi selanjutnya dari transaksi tersebut diantrekan. Ketika transaksi bisa lanjut, operasi antreannya diprioritaskan.

### Jawaban

Kebutuhan lock:

| Transaksi | Operasi | Lock |
|---|---|---|
| T1 | `R1(X)`, `W1(X)` | `XL1(X)` sejak akses pertama |
| T2 | `W2(X)`, `W2(Y)` | `XL2(X)` dan `XL2(Y)` |
| T3 | `W3(Y)` | `XL3(Y)` |

**Penelusuran operasi:**

1. `R1(X)` → T1 mendapat `XL1(X)`, lalu membaca X.
2. `W2(X)` → T2 meminta `XL2(X)`, **blocked** karena X dipegang T1.
3. `W2(Y)` → masuk antrean T2 karena T2 masih blocked.
4. `W3(Y)` → T3 mendapat `XL3(Y)`, lalu menulis Y.
5. `W1(X)` → T1 menulis X dengan X-lock yang masih dimilikinya.
6. `C1` → T1 commit, melepas lock pada X. T2 langsung diprioritaskan.
7. Operasi tertunda `W2(X)` → T2 mendapat `XL2(X)`, lalu menulis X.
8. Operasi tertunda `W2(Y)` → T2 meminta `XL2(Y)`, **blocked lagi** karena Y dipegang T3.
9. `C2` → masuk antrean T2; belum dapat commit karena operasi sebelumnya belum selesai.
10. `C3` → T3 commit, melepas lock pada Y. T2 kembali diprioritaskan.
11. Operasi tertunda `W2(Y)` → T2 mendapat `XL2(Y)`, lalu menulis Y.
12. Operasi tertunda `C2` → T2 commit, melepas lock X dan Y.

**Final schedule lengkap (lock yang berhasil diberikan, R/W/C, dan unlock):**

```text
XL1(X); R1(X);
XL3(Y); W3(Y);
W1(X); C1; UL1(X);
XL2(X); W2(X);
C3; UL3(Y);
XL2(Y); W2(Y);
C2; UL2(X); UL2(Y);
```

> [!note] Mengapa tidak menulis `XL2(X)` langsung setelah `R1(X)`?
> Pada saat itu permintaan X-lock T2 **belum berhasil diberikan**. Di final schedule di atas hanya dicatat pemberian lock yang berhasil; percobaan lock yang blocked dijelaskan pada penelusuran.

**Kesimpulan:** T2 mengalami blocking **dua kali**: pada X karena T1, dan pada Y karena T3. Tidak terjadi deadlock dan semua transaksi selesai.

---

## Soal 6 — Deadlock, Recovery, dan Dua Strategi Prevention

### Soal

Diberikan dua transaksi:

**T1**
```text
SL(E); R(E); XL(F); R(F); XL(G); R(G); W(F); W(G); UL(F); UL(G);
```

**T2**
```text
SL(G); R(G); SL(F); R(F); XL(E); R(E); W(E); UL(G); UL(F); UL(E);
```

Jawab pertanyaan berikut:

1. Perlihatkan contoh *schedule konkuren* kedua transaksi di bawah protokol 2PL yang menyebabkan **deadlock**, serta gambarkan **wait-for graph** saat deadlock terjadi.
2. Jelaskan proses **deadlock recovery** yang dapat dilakukan pada kondisi di bagian (1).
3. Menggunakan schedule dari bagian (1), jelaskan **dua strategi deadlock prevention** yang dapat mencegah deadlock.

### Jawaban 1 — Schedule penyebab deadlock

Salah satu interleaving yang memenuhi urutan instruksi tiap transaksi:

```text
SL1(E); R1(E);
SL2(G); R2(G);
XL1(F); R1(F);
SL2(F);           -- BLOCKED: F sudah memiliki X-lock oleh T1
XL1(G);           -- BLOCKED: G sudah memiliki S-lock oleh T2
```

Pada titik itu:

- T2 meminta **S-lock(F)**, tetapi **T1** memegang X-lock(F), sehingga **T2 menunggu T1**.
- T1 meminta **X-lock(G)**, tetapi **T2** memegang S-lock(G), sehingga **T1 menunggu T2**.
- Tidak ada transaksi yang bisa melanjutkan dan melepaskan lock secara normal.

**Wait-for graph:**

```mermaid
flowchart LR
    T1((T1)) -->|menunggu G yang dikunci T2| T2((T2))
    T2 -->|menunggu F yang dikunci T1| T1
```

**Kesimpulan nomor 1:** Ada siklus $T1 \rightarrow T2 \rightarrow T1$. Oleh karena itu, **deadlock terjadi**.

### Jawaban 2 — Deadlock recovery

Recovery dapat dijalankan dengan tahapan berikut:

1. **Detection:** CC Manager mendeteksi siklus pada wait-for graph.
2. **Victim selection:** Pilih satu transaksi untuk di-abort, misalnya **T2**. Pemilihan korban dapat mempertimbangkan banyaknya pekerjaan yang sudah dilakukan, biaya rollback, dan sumber daya yang telah dipakai.
3. **Rollback dan release:** Batalkan T2, pulihkan perubahan T2 apabila ada, lalu lepaskan lock T2 (terutama S-lock pada G).
4. **Continue:** Berikan X-lock(G) kepada T1, sehingga T1 dapat meneruskan baca/tulis F dan G.
5. **Restart:** Setelah T1 selesai dan seluruh lock relevan dilepaskan, jalankan T2 kembali dari awal.

**Contoh kelanjutan setelah deadlock:**

```text
ABORT2; UL2(G);               -- T2 dibatalkan; lock G dilepas
XL1(G); R1(G); W1(F); W1(G);
UL1(F); UL1(G);
UL1(E);                       -- lihat catatan soal di bawah

RESTART2;
SL2(G); R2(G);
SL2(F); R2(F);
XL2(E); R2(E); W2(E);
UL2(G); UL2(F); UL2(E);
```

> [!warning] Ketidakkonsistenan kecil pada teks transaksi T1
> Instruksi asli T1 **tidak mencantumkan `UL(E)`**, padahal T1 mengambil `SL(E)`. Agar T2 nantinya dapat memperoleh `XL(E)`, T1 harus melepaskan lock E saat transaksi berakhir. Di contoh di atas `UL1(E)` ditambahkan sebagai **asumsi pelepasan lock saat T1 selesai**. Jika tidak ada pelepasan eksplisit maupun otomatis, T2 tetap terblokir pada E. Tambahan `UL1(E)` setelah unlock lain tidak melanggar 2PL.

### Jawaban 3 — Dua strategi deadlock prevention

Soal ini **tidak memberikan timestamp**. Untuk memperlihatkan penerapan kedua strategi, digunakan asumsi:

- `TS(T1) = 1` → **T1 lebih tua**.
- `TS(T2) = 2` → **T2 lebih muda**.

#### a. Wait-Die

Aturan: transaksi lebih tua boleh **wait**; transaksi lebih muda yang meminta lock pada item yang dipegang transaksi lebih tua harus **abort**.

Pada contoh:

```text
SL1(E); R1(E);
SL2(G); R2(G);
XL1(F); R1(F);
SL2(F);              -- T2 lebih muda, tidak boleh wait: ABORT2
ABORT2; UL2(G);
XL1(G); R1(G); ...   -- T1 bisa melanjutkan
```

Saat T2 meminta S-lock(F), F dipegang T1 yang **lebih tua**. Karena T2 adalah pihak yang lebih muda, T2 langsung **die/abort**, sehingga tidak terbentuk siklus wait-for graph.

#### b. Wound-Wait

Aturan: transaksi lebih tua boleh **wound** (memaksa abort transaksi lebih muda); transaksi lebih muda boleh **wait** pada transaksi lebih tua.

Pada contoh:

```text
SL1(E); R1(E);
SL2(G); R2(G);
XL1(F); R1(F);
SL2(F);              -- T2 lebih muda: WAIT
XL1(G);              -- T1 lebih tua daripada pemegang G: WOUND T2
ABORT2; UL2(G);
XL1(G); R1(G); ...   -- T1 bisa melanjutkan
```

T2 pada awalnya **menunggu** F milik T1. Ketika T1 meminta G yang dipegang T2, T1 yang **lebih tua** dapat membuat T2 **abort**, sehingga deadlock dicegah.

**Perbandingan kedua pendekatan:**

| Aspek | Wait-Die | Wound-Wait |
|---|---|---|
| Titik tindakan dalam contoh | Saat T2 meminta `SL(F)` | Saat T1 meminta `XL(G)` |
| Perlakuan terhadap T2 | Abort segera (*die*) | Mula-mula wait, lalu di-abort (*wounded*) |
| Dampak | Lock G milik T2 dilepas | Lock G milik T2 dilepas |
| Akhir | T1 dapat melanjutkan; T2 di-restart nanti | T1 dapat melanjutkan; T2 di-restart nanti |

**Kesimpulan nomor 3:** Dengan asumsi T1 lebih tua dari T2, kedua strategi mencegah deadlock melalui keputusan *wait* atau *abort* yang didasarkan pada timestamp. Transaksi yang di-restart sebaiknya mempertahankan timestamp aslinya agar tidak terus-menerus menjadi transaksi termuda.

---

## Ringkasan akhir enam soal

| Soal | Pokok bahasan | Hasil utama |
|---|---|---|
| 1 | Tambahkan lock dengan 2PL | 2PL dapat menyebabkan deadlock jika ada circular wait |
| 2 | Legalitas suatu schedule | **Legal**; dapat disisipkan lock/unlock yang sesuai 2PL |
| 3 | Automatic locking | T1 diblokir sampai T2 commit; **tidak deadlock** |
| 4 | Wait-Die vs Wound-Wait | Wait-Die: T1 wait; Wound-Wait: T2 abort (dengan asumsi restart yang dinyatakan) |
| 5 | Full schedule dengan SL/XL/UL | T2 diblokir dua kali, tetapi semua transaksi selesai |
| 6 | Deadlock, recovery, prevention | Siklus T1 ↔ T2; recovery lewat rollback; prevention lewat Wait-Die/Wound-Wait |

> [!success] Prinsip penting untuk ujian
> **2PL ≠ deadlock-free.** 2PL mengendalikan konflik akses sehingga schedule yang dihasilkan *conflict-serializable*, sedangkan mekanisme **deadlock detection/recovery** atau **deadlock prevention** menangani kondisi transaksi yang saling menunggu.
