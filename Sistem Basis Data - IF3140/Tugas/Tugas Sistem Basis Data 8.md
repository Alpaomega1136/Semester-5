---
title: "Transaksi Basis Data — ACID, Schedule, dan Serializability"
aliases:
  - "ACID dan Serializability"
  - "Latihan Transaksi Basis Data"
tags:
  - basis-data
  - transaksi
  - acid
  - concurrency-control
  - serializability
---

# Transaksi Basis Data: ACID, Schedule, dan Serializability

> [!abstract] Ringkasan
> Catatan latihan tentang **ACID**, **consistency**, **isolation**, **durability**, **schedule transaksi**, **conflict serializability**, serta cara menggunakan **precedence graph**. Semua contoh di bawah berasal dari soal yang dibahas.

## 1. Ringkasan Konsep

### 1.1 Properti ACID

| Properti | Makna | Contoh |
|---|---|---|
| **Atomicity** | Transaksi terjadi seluruhnya atau tidak sama sekali (*all or nothing*). | Transfer saldo gagal di tengah jalan → perubahan transaksi di-*rollback*. |
| **Consistency** | Transaksi yang benar harus membawa basis data dari satu keadaan yang memenuhi aturan/kendala ke keadaan lain yang juga memenuhinya. | Aturan bisnis dan *constraints* tetap terpenuhi setelah transaksi berhasil. |
| **Isolation** | Transaksi yang berjalan bersamaan tidak boleh saling mengganggu dengan cara yang melanggar tingkat isolasi yang dijanjikan; secara ideal efeknya setara dengan eksekusi serial. | Transaksi konkuren menghasilkan efek seperti suatu urutan eksekusi serial. |
| **Durability** | Setelah transaksi berhasil **commit**, hasilnya bertahan meskipun terjadi kegagalan sistem. | Data yang sudah di-*commit* dapat dipulihkan setelah *crash*. |

> [!important] Tanggung jawab DBMS dan aplikasi
> DBMS menyediakan mekanisme transaksi, *locking/MVCC*, *logging/recovery*, dan penegakan *constraints* yang didefinisikan. Namun, **aturan bisnis dan logika transaksi yang benar tetap memerlukan peran perancang basis data serta programmer**. DBMS tidak otomatis mengetahui semua aturan bisnis yang tidak dinyatakan. Karena itu, klaim bahwa *seluruh* properti ACID menjadi tanggung jawab DBMS **sepenuhnya** terlalu mutlak.
>
> Tingkat isolasi nyata dapat berbeda (misalnya `READ COMMITTED` vs `SERIALIZABLE`). Pernyataan bahwa semua transaksi selalu tampak sepenuhnya serial berlaku sebagai **gambaran ideal isolasi/serializability**, bukan jaminan pada semua tingkat isolasi DBMS.

### 1.2 Istilah Penting

- **Transaksi serial**: seluruh operasi satu transaksi selesai sebelum operasi transaksi lain dijalankan; contoh `T1 T1 T1 T2 T2 T2`.
- **Interleaving**: operasi dari transaksi berbeda **disisipkan** satu sama lain; tidak harus bergantian tepat satu per satu. Contoh `T1 T2 T1 T1 T2 T2`.
- **Serializable schedule**: schedule yang efeknya ekuivalen dengan *suatu* schedule serial, menurut jenis ekuivalensi yang dipakai.
- **Conflict equivalent**: dua schedule mempertahankan urutan relatif semua pasangan operasi yang saling berkonflik.
- **Conflict serializable**: sebuah schedule *conflict equivalent* dengan suatu schedule serial.
- **Precedence graph**: simpul = transaksi; sisi `Ti → Tj` berarti ada operasi `Ti` yang harus mendahului operasi `Tj` akibat konflik.

**Dua operasi berkonflik** jika: (1) berasal dari transaksi berbeda, (2) mengakses item data yang sama, dan (3) **setidaknya satu operasi adalah `write`**. Contoh konflik: `R₁(A)` dengan `W₂(A)`; `W₁(A)` dengan `R₂(A)`; `W₁(A)` dengan `W₂(A)`. Dua operasi baca (`R`–`R`) **bukan** konflik.

> [!tip] Uji conflict serializability
> Buat sisi `Ti → Tj` untuk setiap pasangan operasi berkonflik yang urutannya `Ti` lebih dulu dari `Tj`. **Graf tanpa cycle** → *conflict serializable*. **Graf memiliki cycle** → *tidak conflict serializable*. Jika tanpa cycle, suatu *topological order* graf memberi urutan serial ekuivalennya.

---

## 2. Soal 1 — Apakah ACID Sepenuhnya Tanggung Jawab DBMS?

**Pernyataan:**

> Terpenuhinya seluruh properti dari transaksi (*ACID Property*) merupakan tanggung jawab DBMS sepenuhnya.

**Jawaban: `False`.**

**Alasan:** DBMS menangani banyak aspek Atomicity, Isolation, Durability, dan penegakan batasan data yang didefinisikan. Akan tetapi, tercapainya **Consistency** juga bergantung pada *schema constraints*, aturan bisnis, serta implementasi logika transaksi oleh aplikasi/programmer.

**Contoh:** Sebuah transaksi memindahkan saldo Rp100 dari rekening A ke B. Jika program hanya menambah saldo B tanpa mengurangi saldo A, DBMS mungkin tetap bisa mengeksekusi dan meng-*commit* transaksi tersebut jika aturan bisnis tidak dinyatakan sebagai constraint. Secara teknis transaksi berhasil, tetapi aturan total saldo tidak terpenuhi.

**Inti:** Jangan menyamakan mekanisme yang disediakan DBMS dengan tanggung jawab menentukan seluruh aturan bisnis.

## 3. Soal 2 — Identifikasi Durability

**Pertanyaan:**

> Semua perubahan terhadap basis data oleh transaksi yang **commit** harus bertahan dan tidak boleh hilang seandainya terjadi kegagalan sistem. Properti manakah yang dideskripsikan?

Pilihan: Atomicity, Consistency, Isolation, Durability.

**Jawaban: `Durability`.**

Alasan: Hasil transaksi yang telah di-*commit* tetap tersimpan atau dapat dipulihkan melalui mekanisme *recovery*, meskipun sistem mengalami kegagalan.

## 4. Soal 3 — Makna Isolation

**Pernyataan:**

> Properti *isolation* dari transaksi basis data memberikan kesan seolah-olah hanya ada satu transaksi yang berjalan dalam sistem meskipun sejumlah transaksi sedang berjalan secara bersama-sama.

**Jawaban: `True` (dalam pengertian ideal/konseptual pada materi ACID).**

**Alasan:** Isolasi dirancang agar eksekusi konkuren tidak menyebabkan transaksi saling mengganggu secara tidak benar. Dalam pengertian **serializability**, hasilnya dapat dianggap setara dengan suatu eksekusi serial meskipun operasinya terjadi bersamaan.

> [!note] Nuansa praktik
> Pada sistem DBMS nyata, perilaku aktual tergantung *isolation level*. Tingkat seperti `READ COMMITTED` tidak selalu menjamin hasil yang setara dengan schedule serial; tingkat `SERIALIZABLE` ditujukan untuk jaminan ini.

---

## 5. Soal 4 — Schedule T1/T2 pada X dan Y

**Diketahui:** nilai awal $X=1000$ dan $Y=2000$, dengan syarat konsistensi:

$$
X+Y=3000
$$

Schedule:

| Langkah | T1 | T2 |
|---:|---|---|
| 1 | `read(X)` | |
| 2 | `X := X - 100` | |
| 3 | `write(X)` | |
| 4 | | `read(X)` |
| 5 | | `temp := X * 0.2` |
| 6 | | `X := X - temp` |
| 7 | | `write(X)` |
| 8 | `read(Y)` | |
| 9 | `Y := Y + 100` | |
| 10 | `write(Y)` | |
| 11 | | `read(Y)` |
| 12 | | `Y := Y + temp` |
| 13 | | `write(Y)` |

**Pertanyaan:** Pernyataan yang benar?

1. Schedule tidak menjaga konsistensi basis data.
2. Schedule **conflict equivalent dengan schedule serial `T1 → T2`**.
3. Schedule conflict equivalent dengan schedule serial `T2 → T1`.
4. Schedule tidak conflict serializable.

**Jawaban: Pilihan 2 — conflict equivalent dengan serial `T1 → T2`.**

### 5.1 Hitung hasil akhir

1. T1 mengurangi X sebesar 100: $X = 1000-100=900$.
2. T2 membaca X hasil T1 dan menghitung $\text{temp}=900(0.2)=180$.
3. T2 mengurangi X: $X=900-180=720$.
4. T1 menambah Y sebesar 100: $Y=2000+100=2100$.
5. T2 menambah Y sebesar `temp`: $Y=2100+180=2280$.

Hasil akhir:

$$
(X,Y)=(720,2280),\qquad X+Y=3000
$$

Jadi **konsistensi tetap terjaga**.

### 5.2 Periksa konflik dan precedence graph

- Pada **X**, seluruh operasi T1 yang relevan mendahului operasi T2 → sisi **`T1 → T2`**.
- Pada **Y**, seluruh operasi T1 yang relevan juga mendahului operasi T2 → sisi **`T1 → T2`**.
- Tidak ada sisi **`T2 → T1`**. Dengan demikian, **tidak ada cycle**.

```mermaid
flowchart LR
  T1((T1)) --> T2((T2))
```

Urutan serial yang sesuai adalah **`T1 → T2`**. Perhatikan: operasinya memang diselingi antar-item X dan Y, tetapi **tetap conflict serializable** karena urutan semua pasangan yang berkonflik searah.

---

## 6. Soal 5 — A/B, Konsistensi, dan Write Skew

Diberikan dua transaksi:

| T1 | T2 |
|---|---|
| `read(A);` | `read(B);` |
| `read(B);` | `read(A);` |
| `if A = 0 then B := B + 1;` | `if B = 0 then A := A + 1;` |
| `write(B);` | `write(A);` |

Kondisi awal:

$$
A=B=0
$$

Syarat konsistensi:

$$
A=0\ \lor\ B=0
$$

Artinya, **minimal salah satu dari A atau B harus bernilai nol**.

### 6.1 Nomor 1 — Setiap eksekusi serial menjaga konsistensi

**Kasus serial `T1 → T2`:**

- T1 membaca $A=0$ dan $B=0$; kondisi `A=0` terpenuhi sehingga $B:=B+1=1$.
- Setelah T1: $(A,B)=(0,1)$.
- T2 kemudian membaca $B=1$; kondisi `B=0` salah sehingga A tidak berubah.
- **Hasil akhir: $(A,B)=(0,1)$.** Syarat terpenuhi karena $A=0$.

**Kasus serial `T2 → T1`:**

- T2 membaca $B=0$ dan $A=0$; kondisi `B=0` terpenuhi sehingga $A:=A+1=1$.
- Setelah T2: $(A,B)=(1,0)$.
- T1 kemudian membaca $A=1$; kondisi `A=0` salah sehingga B tidak berubah.
- **Hasil akhir: $(A,B)=(1,0)$.** Syarat terpenuhi karena $B=0$.

| Urutan | Hasil akhir | Memenuhi $A=0\lor B=0$? |
|---|---|---|
| `T1 → T2` | `(0,1)` | Ya |
| `T2 → T1` | `(1,0)` | Ya |

**Kesimpulan nomor 1:** Kedua kemungkinan eksekusi serial tersebut menjaga konsistensi untuk kondisi awal yang diberikan.

### 6.2 Nomor 2 — Contoh schedule concurrent yang tidak serializable

| Langkah | T1 | T2 |
|---:|---|---|
| 1 | `read(A)` → 0 | |
| 2 | | `read(B)` → 0 |
| 3 | `read(B)` → 0 | |
| 4 | | `read(A)` → 0 |
| 5 | `if A=0 then B:=B+1` → B lokal = 1 | |
| 6 | | `if B=0 then A:=A+1` → A lokal = 1 |
| 7 | `write(B)` → B basis data = 1 | |
| 8 | | `write(A)` → A basis data = 1 |

**Hasil akhir:**

$$
(A,B)=(1,1)
$$

Sehingga:

$$
(A=0\lor B=0)=(\text{false}\lor\text{false})=\text{false}
$$

Schedule ini **melanggar consistency requirement**. Kedua transaksi sempat membaca keadaan lama dan masing-masing memutuskan memperbarui variabel yang berbeda; pola seperti ini dikenal sebagai **write skew**.

**Conflict graph:**

- `R₁(A)` terjadi sebelum `W₂(A)` → **`T1 → T2`**.
- `R₂(B)` terjadi sebelum `W₁(B)` → **`T2 → T1`**.

```mermaid
flowchart LR
  T1((T1)) --> T2((T2))
  T2 --> T1
```

Graf memiliki **cycle** `T1 → T2 → T1`. Jadi schedule tersebut **tidak conflict serializable**. Selain itu, hasil `(1,1)` tidak sama dengan hasil kedua urutan serial pada kondisi awal ini.

> [!important] Dua pembahasan yang berbeda
> **Tidak konsisten** menjelaskan pelanggaran aturan $A=0\lor B=0$, sedangkan **tidak conflict serializable** dibuktikan secara formal melalui *cycle* dalam precedence graph. Untuk soal ini, kedua temuan saling mendukung, tetapi secara umum jangan menyamakan kedua istilah.

### 6.3 Nomor 3 — Apakah eksekusi concurrent bisa serializable?

**Jawaban bergantung pada makna "concurrent":**

- Jika yang dimaksud adalah **kedua transaksi benar-benar memiliki operasi yang saling interleaving**, maka untuk pasangan T1 dan T2 pada soal ini **tidak ada interleaving nontrivial yang conflict serializable**.
- Jika penjadwal **boleh menjalankan operasi secara efektif serial** (walaupun dua transaksi tersedia untuk dijadwalkan), maka **bisa**: jalankan seluruh T1 kemudian seluruh T2, atau sebaliknya.

**Mengapa setiap interleaving nontrivial menimbulkan cycle pada soal ini?**

Urutan operasi tiap transaksi tetap:

- T1: `R₁(A) → R₁(B) → W₁(B)` (perhitungan lokal di antaranya).
- T2: `R₂(B) → R₂(A) → W₂(A)` (perhitungan lokal di antaranya).

Karena `W₁(B)` adalah operasi basis data terakhir T1 dan `W₂(A)` adalah operasi basis data terakhir T2, interleaving yang betul-betul menyisipkan operasi kedua transaksi sebelum salah satunya selesai mengakibatkan kedua arah konflik muncul. Jika `R₁(A)` lebih dulu daripada `W₂(A)`, ada `T1 → T2`; dan jika `R₂(B)` lebih dulu daripada `W₁(B)`, ada `T2 → T1`. Untuk menghindari cycle salah satu transaksi harus menyelesaikan operasi-operasinya sebelum transaksi lain mulai mengakses item tersebut, yang pada bentuk transaksi ini menghasilkan jadwal efektif serial.

**Kalimat jawaban singkat yang aman:**

> Eksekusi serializable dimungkinkan jika transaksi dijalankan secara efektif serial (`T1 → T2` atau `T2 → T1`). Akan tetapi, untuk dua transaksi ini, setiap interleaving operasi yang nontrivial menghasilkan konflik dua arah dan cycle pada precedence graph, sehingga tidak conflict serializable.

> [!note] Jangan generalisasi
> **Interleaving tidak selalu menyebabkan schedule tidak serializable.** Justru Soal 4 merupakan contoh schedule dengan operasi T1 dan T2 terseling pada item berbeda yang **tetap conflict serializable**.

---

## 7. Rangkuman Jawaban Cepat

| No. | Fokus soal | Jawaban |
|---:|---|---|
| 1 | Semua ACID sepenuhnya tanggung jawab DBMS | **False**; logika konsistensi juga melibatkan aplikasi dan perancangan basis data. |
| 2 | Data hasil *commit* bertahan setelah kegagalan | **Durability**. |
| 3 | Isolation memberi kesan transaksi berjalan sendiri | **True**, sebagai konsep ideal; perhatikan *isolation level* di DBMS nyata. |
| 4 | Schedule T1/T2 untuk X dan Y | **Pilihan 2**: conflict equivalent dengan serial **`T1 → T2`**; $X=720$, $Y=2280$. |
| 5.1 | Dua urutan serial untuk A/B | **Keduanya konsisten**: `(0,1)` atau `(1,0)`. |
| 5.2 | Contoh concurrent tidak serializable | Baca kondisi lama sebelum kedua penulisan → `(1,1)`; graf **cycle**. |
| 5.3 | Bisa serializable? | **Bisa jika efektif serial; tidak jika disyaratkan interleaving nontrivial** untuk dua transaksi ini. |

## 8. Checklist Saat Mengerjakan Soal Schedule

1. Tuliskan kondisi awal dan *consistency requirement*.
2. Urutkan operasi `read`, perubahan nilai lokal, dan `write` **sesuai schedule**.
3. Bedakan **nilai yang sudah ditulis ke basis data** dari **nilai lokal yang dibaca transaksi**.
4. Hitung hasil akhir dan uji aturan konsistensi.
5. Cari pasangan konflik antartransaksi: item sama dan setidaknya ada satu `write`.
6. Gambar precedence graph; cari apakah ada *cycle*.
7. Jika acyclic, urutan topologis memberikan schedule serial yang conflict equivalent.
8. Pisahkan kesimpulan **konsisten/tidak** dari **serializable/tidak**.

**Kata kunci:** [[Basis Data]] · [[Transactions]] · [[ACID]] · [[Concurrency Control]] · [[Serializability]] · [[Precedence Graph]]
