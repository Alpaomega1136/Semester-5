1.![[Pasted image 20261009080526.png]]2. 
![[Pasted image 20261009081553.png]]
---

# Latihan dan Pembahasan: Tree Protocol & Multiple Granularity Locking

> [!info] Cakupan
> Catatan ini hanya mencakup **dua soal terakhir**: (1) *Tree Protocol* dan (2) *Multiple Granularity Locking* (MGL). Soal, jawaban, serta alasan pemilihan lock disajikan bersama diagram Mermaid yang dapat dirender langsung di Obsidian.

---

# A. Tree Protocol

## A.1 Soal

Diberikan dua transaksi berikut:

```text
T1: R(E); R(F); R(G); W(F); W(G);
T2: R(G); R(F); R(E); W(E);
```

**Pertanyaan:**

Tuliskan instruksi **lock** dan **unlock** pada kedua transaksi tersebut sehingga mengikuti **Tree Protocol** dengan *partial ordering* terhadap item yang ditunjukkan dalam pohon berikut. **Urutan perintah read dan write diasumsikan tidak berubah.**

```mermaid
flowchart TD
    A --> B
    A --> C
    B --> D
    B --> E
    B --> F
    D --> G
    D --> H
    E --> I
    H --> J
```

## A.2 Konsep yang digunakan

Aturan **Tree Protocol** standar:

1. Transaksi boleh mengambil lock pertama pada node mana pun.
2. Untuk mengambil lock pada node berikutnya, transaksi **harus masih memegang lock pada parent** node tersebut.
3. Lock boleh dilepaskan kapan saja.
4. Lock yang sudah dilepaskan **tidak boleh diambil kembali** oleh transaksi yang sama.

> [!note] Notasi
> `XL_i(X)` = transaksi Ti memperoleh *exclusive lock* pada item X.  
> `UL_i(X)` = transaksi Ti melepas lock pada item X.  
> Contoh di bawah menggunakan **exclusive lock**, sesuai bentuk standar Tree Protocol, termasuk untuk pembacaan. Berbeda dari 2PL biasa, Tree Protocol mengizinkan pengambilan lock baru setelah sebuah lock dilepaskan, asalkan aturan parent dan larangan *relock* dipenuhi.

Node-node yang relevan: `B` merupakan parent dari `D`, `E`, dan `F`; sementara `D` merupakan parent dari `G`. Karena itu `B` dapat dijadikan lock pertama untuk kedua transaksi; tidak perlu mengunci `A` terlebih dahulu.

## A.3 Jawaban T1

Urutan operasi asli **tidak berubah**: `R(E) → R(F) → R(G) → W(F) → W(G)`.

```text
T1:
XL1(B);
XL1(E);
R1(E);
UL1(E);
XL1(F);
R1(F);
XL1(D);
XL1(G);
R1(G);
W1(F);
UL1(F);
W1(G);
UL1(G);
UL1(D);
UL1(B);
```

**Penjelasan:**

- `XL1(B)` diperoleh sebagai lock pertama; B adalah parent dari E, F, dan D.
- Selagi B terkunci, T1 dapat memperoleh lock E dan membacanya. E tidak digunakan lagi sehingga `UL1(E)` aman.
- Selagi B terkunci, T1 memperoleh lock F untuk `R1(F)` dan mempertahankannya sampai `W1(F)`.
- Untuk mengakses G, T1 terlebih dahulu memperoleh `XL1(D)` saat masih memegang B, kemudian `XL1(G)` saat masih memegang D.
- Setelah `R1(G)`, T1 menulis F dan G sesuai urutan asli lalu melepas seluruh lock yang tersisa. Tidak ada item yang dikunci ulang.

## A.4 Jawaban T2

Urutan operasi asli **tidak berubah**: `R(G) → R(F) → R(E) → W(E)`.

```text
T2:
XL2(B);
XL2(D);
XL2(G);
R2(G);
UL2(G);
UL2(D);
XL2(F);
R2(F);
UL2(F);
XL2(E);
R2(E);
W2(E);
UL2(E);
UL2(B);
```

**Penjelasan:**

- T2 mulai dari `XL2(B)`, lalu memperoleh lock D dan G melalui jalur parent-child `B → D → G`.
- Setelah `R2(G)`, G dan D tidak diperlukan lagi, sehingga kedua lock dapat dilepaskan.
- B tetap terkunci. Karena F adalah anak B, T2 boleh mengambil `XL2(F)` untuk membaca F.
- T2 melepas F, lalu mengambil `XL2(E)` ketika B masih terkunci. Lock E dipertahankan untuk `R2(E)` dan `W2(E)`.
- Setelah selesai, lock E dan B dilepas; tidak ada *relock*.

### Pemeriksaan validitas

| Syarat Tree Protocol | T1 | T2 |
|---|---|---|
| Lock pertama boleh pada node mana pun | ✅ B | ✅ B |
| Parent masih terkunci ketika child di-lock | ✅ | ✅ |
| Tidak ada item yang di-lock kembali setelah di-unlock | ✅ | ✅ |
| Urutan R/W asli tetap | ✅ | ✅ |

> [!success] Kesimpulan soal Tree Protocol
> Kedua susunan instruksi di atas **valid menurut Tree Protocol**. Susunan tersebut merupakan salah satu jawaban yang mungkin; penempatan unlock bisa berbeda selama seluruh aturan tetap dipenuhi.

---

# B. Multiple Granularity Locking (MGL)

## B.1 Soal dan hierarki database

**Soal:** Hierarki granularitas item pada suatu basis data didefinisikan sebagai berikut.

```mermaid
flowchart TD
    DB --> A1
    DB --> A2
    A1 --> Fa
    A1 --> Fb
    A2 --> Fc
    Fa --> ra1
    Fa --> ra2
    Fa --> ran["ra_n (dan record lainnya)"]
    Fb --> rb1
    Fb --> rbk["rb_k (dan record lainnya)"]
    Fc --> rc1
    Fc --> rcm["rc_m (dan record lainnya)"]
```

**Pertanyaan 1.** Apabila T1 sedang melakukan penulisan untuk `ra2` dan `rb1`, tuliskan daftar lock yang dimiliki oleh T1. Apakah pada saat ini T2 dapat melakukan penulisan untuk `rb3`? Tuliskan daftar lock yang diperoleh T2 hingga berhasil melakukan operasinya atau harus menunggu lock.

**Pertanyaan 2.** Apabila T1 sedang melakukan pembacaan untuk hampir semua record pada file `Fb` dan melakukan penulisan untuk `rb3` dan `rb4`, tuliskan daftar lock yang dimiliki T1. Apakah pada saat ini T2 dapat melakukan pembacaan untuk `rb1`? Bagaimana dengan T3 yang ingin melakukan penulisan terhadap `rb5`? Tuliskan daftar lock yang diperoleh T2 dan T3 hingga berhasil melakukan operasinya atau harus menunggu lock.

**Pertanyaan 3.** Apabila T1 sedang melakukan operasi seperti pada soal 2, apakah pada saat ini T2 dapat melakukan pembacaan untuk seluruh record pada `Fb`? Tuliskan daftar lock yang diperoleh T2 hingga berhasil melakukan operasinya atau harus menunggu lock.

## B.2 Konsep dan notasi lock

| Lock | Kepanjangan | Fungsi |
|---|---|---|
| `S` | *Shared* | Membaca item |
| `X` | *Exclusive* | Mengubah/menulis item |
| `IS` | *Intention Shared* | Berniat mengambil lock S pada descendant |
| `IX` | *Intention Exclusive* | Berniat mengambil lock X pada descendant |
| `SIX` | *Shared + Intention Exclusive* | Membaca node beserta seluruh isinya dan berniat menulis sebagian descendant |

**Tabel kompatibilitas:** ✅ dapat bersamaan, ❌ konflik.

| Diminta / Sudah ada | IS | IX | S | SIX | X |
|---|:---:|:---:|:---:|:---:|:---:|
| **IS** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **IX** | ✅ | ✅ | ❌ | ❌ | ❌ |
| **S** | ✅ | ❌ | ✅ | ❌ | ❌ |
| **SIX** | ✅ | ❌ | ❌ | ❌ | ❌ |
| **X** | ❌ | ❌ | ❌ | ❌ | ❌ |

> [!important] Asumsi jawaban
> Gunakan penguncian **top-down** dari `DB` hingga record. Untuk soal 2 dan 3, T1 memakai **SIX(Fb)** sebagai pilihan efisien karena membaca hampir seluruh `Fb` sekaligus menulis beberapa record. Pilihan granularity lock dapat memengaruhi apakah transaksi lain terblokir; jawaban berikut konsisten dengan pilihan SIX tersebut.

## B.3 Jawaban soal 1 — T1 menulis ra2 dan rb1, T2 menulis rb3

### Daftar lock T1

```text
IX1(DB);
IX1(A1);
IX1(Fa); X1(ra2);
IX1(Fb); X1(rb1);
```

| Item | Lock T1 | Alasan |
|---|---|---|
| DB | IX | Ada penulisan pada descendant DB |
| A1 | IX | Ada penulisan pada descendant A1 |
| Fa | IX | Akan menulis ra2 |
| ra2 | X | Penulisan langsung pada ra2 |
| Fb | IX | Akan menulis rb1 |
| rb1 | X | Penulisan langsung pada rb1 |

### Daftar lock T2

```text
IX2(DB);    -- Granted
IX2(A1);    -- Granted
IX2(Fb);    -- Granted
X2(rb3);    -- Granted
W2(rb3);    -- Berhasil
```

**Alasan:** Lock `IX` T1 dan T2 kompatibel pada DB, A1, dan Fb. Lock X T1 berada pada `rb1` (dan `ra2`), sedangkan T2 menulis `rb3`, item berbeda. Dengan demikian **T2 dapat menulis rb3 tanpa menunggu**.

> [!success] Jawaban soal 1
> **T2 berhasil menulis rb3.**

## B.4 Jawaban soal 2 — T1 membaca hampir semua Fb dan menulis rb3, rb4

### Daftar lock T1

```text
IX1(DB);
IX1(A1);
SIX1(Fb);
X1(rb3);
X1(rb4);
```

Lock `SIX1(Fb)` berarti T1 memperoleh akses baca pada seluruh Fb serta dapat meminta X-lock untuk record tertentu. T1 mengambil `X1(rb3)` dan `X1(rb4)` karena menulis kedua record tersebut.

### (a) T2 membaca rb1

```text
IS2(DB);    -- Granted
IS2(A1);    -- Granted
IS2(Fb);    -- Granted
S2(rb1);    -- Granted
R2(rb1);    -- Berhasil
```

**Alasan:**
- `IS2(DB)` dan `IS2(A1)` kompatibel dengan `IX1(DB)` dan `IX1(A1)`.
- `IS2(Fb)` kompatibel dengan `SIX1(Fb)`.
- T1 tidak memegang X-lock pada `rb1`; X-lock hanya pada `rb3` dan `rb4`.

**Kesimpulan:** T2 **dapat membaca rb1**.

### (b) T3 menulis rb5

```text
IX3(DB);    -- Granted
IX3(A1);    -- Granted
IX3(Fb);    -- WAIT / Blocked, konflik dengan SIX1(Fb)
```

**Alasan:**
- `IX3(DB)` dan `IX3(A1)` kompatibel dengan IX milik T1.
- Namun, `IX3(Fb)` **tidak kompatibel** dengan `SIX1(Fb)`.
- Karena gagal memperoleh IX pada Fb, T3 **belum dapat** memperoleh `X3(rb5)`.

Setelah T1 melepaskan SIX-lock pada Fb (serta memenuhi aturan protokol pelepasan lock), T3 dapat melanjutkan:

```text
IX3(Fb);    -- Granted setelah konflik hilang
X3(rb5);    -- Granted
W3(rb5);    -- Berhasil
```

**Kesimpulan:** T3 **harus menunggu**.

> [!note] Mengapa berbeda antara T2 dan T3?
> `IS` kompatibel dengan `SIX`, tetapi `IX` tidak kompatibel dengan `SIX`. T2 hanya membaca record yang tidak sedang di-X-lock, sedangkan T3 meminta hak menulis pada descendant Fb.

## B.5 Jawaban soal 3 — T2 membaca seluruh record pada Fb

Lock T1 **sama seperti pada soal 2**:

```text
IX1(DB); IX1(A1); SIX1(Fb); X1(rb3); X1(rb4);
```

Karena T2 hendak membaca **seluruh file Fb**, pilihan yang sesuai adalah meminta `S` langsung pada level file:

```text
IS2(DB);    -- Granted
IS2(A1);    -- Granted
S2(Fb);     -- WAIT / Blocked, konflik dengan SIX1(Fb)
```

**Alasan:** `IS` pada DB dan A1 kompatibel dengan IX milik T1. Namun, `S2(Fb)` **tidak kompatibel** dengan `SIX1(Fb)`, sehingga permintaan lock T2 ditahan. Jika T2 mencoba membaca record satu per satu, T2 tetap tidak dapat menuntaskan pembacaan seluruh file selama record `rb3` dan `rb4` masih di-X-lock oleh T1.

Setelah konflik lock hilang:

```text
S2(Fb);        -- Granted
R2(seluruh Fb); -- Berhasil
```

> [!warning] Jawaban soal 3
> **T2 tidak dapat langsung membaca seluruh Fb; T2 harus menunggu.**

## B.6 Ringkasan Multiple Granularity Locking

| Nomor | Transaksi yang diuji | Permintaan penting | Hasil | Penyebab |
|---|---|---|---|---|
| 1 | T2 menulis rb3 | `IX(Fb)`, `X(rb3)` | ✅ Berhasil | IX kompatibel dengan IX; X pada record berbeda |
| 2a | T2 membaca rb1 | `IS(Fb)`, `S(rb1)` | ✅ Berhasil | IS kompatibel dengan SIX; rb1 tidak di-X-lock |
| 2b | T3 menulis rb5 | `IX(Fb)` | ⏳ Menunggu | IX tidak kompatibel dengan SIX |
| 3 | T2 membaca seluruh Fb | `S(Fb)` | ⏳ Menunggu | S tidak kompatibel dengan SIX |

---

# C. Ringkasan Perbedaan Kedua Protokol

| Aspek | Tree Protocol | Multiple Granularity Locking |
|---|---|---|
| Struktur | Hierarki parent-child | Hierarki granularitas DB → area → file → record |
| Fokus | Aturan urutan memperoleh/melepas lock | Kompatibilitas lock di beberapa tingkat granularitas |
| Jenis lock pada contoh | XL | IS, IX, S, SIX, X |
| Hal yang perlu dicek | Parent di-lock saat mengunci child; tidak boleh relock | Intention lock pada ancestor dan kompatibilitas di node tujuan |

> [!summary] Inti materi
> **Tree Protocol:** urutan penguncian mengikuti parent-child dan item yang sudah di-unlock tidak boleh di-lock lagi.  
> **Multiple Granularity Locking:** gunakan intention lock pada ancestor dan pastikan permintaan lock kompatibel dengan lock yang sudah ada.
