# Latihan IF3170 — Data Understanding

## Credit Default Prediction

Sebuah bank ingin membangun model AI untuk memprediksi **kredit macet (Credit Default Prediction)** pada nasabah. Berikut hasil pemeriksaan kualitas data berdasarkan dataset pada soal.

---

# A. Pemeriksaan Kelengkapan Data

## 1. Jumlah Record dan Atribut

Dataset memiliki:

- **20 record**
- **7 atribut**

Atribut yang tersedia:

| Atribut | Tipe Data |
|---|---|
| ID Nasabah | Kategorikal / Identifier |
| Umur | Numerik |
| Pendapatan (Juta/bln) | Numerik |
| StatusNikah | Kategorikal |
| LamaKerja (th) | Numerik |
| Jumlah Pinjaman (Juta) | Numerik |
| Kredit Macet | Kategorikal / Target |

> Walaupun ID `N019` muncul dua kali, keduanya tetap dihitung sebagai dua record pada dataset awal.

---

## 2. Missing Value

Terdapat **1 missing value**, yaitu:

- **ID Nasabah:** N008
- **Atribut:** Pendapatan
- **Nilai:** `-`

Nilai `-` dianggap sebagai data yang hilang.

Sementara itu, nilai `-2` pada atribut `LamaKerja` milik N013 bukan missing value, tetapi termasuk **data tidak valid / data error** karena lama kerja tidak dapat bernilai negatif.

---

## 3. Persentase Missing Value pada Setiap Atribut

Rumus:

$$
\text{Missing Value (\%)} =
\frac{\text{Jumlah Nilai Hilang}}{\text{Total Record}}
\times 100\%
$$

Untuk atribut Pendapatan:

$$
\frac{1}{20}\times100\%=5\%
$$

| Atribut | Jumlah Missing | Persentase |
|---|---:|---:|
| ID Nasabah | 0 | 0% |
| Umur | 0 | 0% |
| Pendapatan | 1 | 5% |
| StatusNikah | 0 | 0% |
| LamaKerja | 0 | 0% |
| Jumlah Pinjaman | 0 | 0% |
| Kredit Macet | 0 | 0% |

**Kesimpulan:** hanya atribut **Pendapatan** yang memiliki missing value, yaitu sebesar **5%**.

---

# B. Pemeriksaan Kualitas Data

## 4. Identifikasi Seluruh Masalah Kualitas Data

| ID Nasabah | Atribut | Masalah |
|---|---|---|
| N007 | Umur | Nilai `500` tidak realistis |
| N008 | Pendapatan | Missing value (`-`) |
| N009 | StatusNikah | Ditulis `menikah`, tidak konsisten dengan `Menikah` |
| N011 | StatusNikah | Ditulis `Single`, berbeda dengan kategori `Belum Menikah` |
| N013 | LamaKerja | Bernilai `-2`, tidak valid |
| N017 | StatusNikah | Ditulis `MENIKAH`, tidak konsisten |
| N018 | Jumlah Pinjaman | Nilai `9000` sangat ekstrem |
| N019 | Seluruh atribut | Record muncul dua kali secara identik |

Secara keseluruhan terdapat **8 kasus masalah kualitas data**.

---

## 5. Pengelompokan Masalah Berdasarkan Kategori

| Kategori | Jumlah Kasus | Lokasi |
|---|---:|---|
| Missing Value | 1 | N008 — Pendapatan |
| Data Tidak Konsisten | 3 | N009, N011, N017 — StatusNikah |
| Data Duplikat | 1 | N019 |
| Outlier / Data Error | 3 | N007, N013, N018 |
| **Total** | **8** | |

### a. Missing Value

N008 tidak memiliki nilai Pendapatan.

### b. Data Tidak Konsisten

Pada atribut `StatusNikah` terdapat beberapa cara penulisan yang berbeda:

- `Menikah`
- `menikah`
- `MENIKAH`

Ketiganya memiliki makna yang sama, tetapi dapat dianggap sebagai kategori berbeda oleh sistem.

Selain itu, kategori `Single` pada N011 perlu distandarkan menjadi `Belum Menikah`.

### c. Data Duplikat

Record N019 muncul dua kali dengan seluruh nilai atribut yang sama.

### d. Outlier / Data Error

Terdapat tiga nilai yang tidak wajar:

- N007 memiliki umur `500` tahun.
- N013 memiliki lama kerja `-2` tahun.
- N018 memiliki jumlah pinjaman `9000` juta.

Nilai pinjaman N018 sangat ekstrem dibandingkan record lain sehingga perlu diverifikasi terlebih dahulu apakah benar atau merupakan kesalahan pencatatan.

---

# C. Analisis Dampak

## 6. Dampak Masalah Kualitas Data terhadap Model Klasifikasi

| Masalah | Dampak terhadap Model |
|---|---|
| Missing Value | Dapat menyebabkan algoritma gagal memproses data jika tidak mendukung nilai kosong. Jika record langsung dibuang, jumlah data juga berkurang. |
| Data Tidak Konsisten | Kategori dengan arti sama dapat dianggap berbeda, terutama setelah proses encoding. |
| Data Duplikat | Memberikan bobot berlebihan pada record tertentu dan dapat menyebabkan model bias. Jika duplikat tersebar antara data train dan test, evaluasi dapat menjadi terlalu optimistis. |
| Outlier / Data Error | Dapat mengubah distribusi data, statistik, proses normalisasi, dan decision boundary model. |

Contohnya, jika menggunakan **One-Hot Encoding**, maka kategori:

- `Menikah`
- `menikah`
- `MENIKAH`

dapat dianggap sebagai tiga kategori berbeda walaupun secara makna sebenarnya sama.

---

## 7. Masalah yang Paling Berbahaya

Masalah yang paling berbahaya pada dataset ini adalah **Outlier / Data Error**, terutama nilai numerik yang sangat ekstrem atau tidak masuk akal.

Alasannya:

1. Umur `500` tahun pada N007 jelas tidak realistis.
2. Lama kerja `-2` tahun pada N013 tidak mungkin terjadi.
3. Pinjaman `9000` juta pada N018 sangat jauh dibandingkan mayoritas data lain yang berada pada kisaran sekitar `60–200` juta.

Nilai seperti ini dapat:

- mengubah distribusi data,
- memengaruhi nilai mean dan standard deviation,
- mengganggu proses normalisasi,
- dan memengaruhi decision boundary model.

Dampaknya terutama terasa pada algoritma yang sensitif terhadap skala dan jarak, seperti **Logistic Regression, SVM, dan KNN**, tergantung preprocessing yang digunakan.

---

# D. Rekomendasi Perbaikan

## 8. Usulan Tindakan Perbaikan

| ID | Masalah | Rekomendasi |
|---|---|---|
| N007 | Umur = 500 | Verifikasi ke data asli. Jika nilai benar tidak tersedia, lakukan imputasi menggunakan median umur. |
| N008 | Pendapatan kosong | Imputasi menggunakan median pendapatan. |
| N009 | `menikah` | Standarkan menjadi `Menikah`. |
| N011 | `Single` | Standarkan menjadi `Belum Menikah`. |
| N013 | LamaKerja = -2 | Verifikasi ke data asli. Jika tidak dapat diperbaiki, imputasi median. |
| N017 | `MENIKAH` | Standarkan menjadi `Menikah`. |
| N018 | Pinjaman = 9000 | Verifikasi sumber data. Jika terbukti salah dan nilai asli tidak diketahui, lakukan imputasi median. |
| N019 | Duplikasi | Hapus salah satu record yang identik. |

Untuk data numerik, **median** lebih cocok dibandingkan mean karena median lebih tahan terhadap pengaruh nilai ekstrem.

Sebagai contoh, jika imputasi dilakukan berdasarkan kelompok `StatusNikah` setelah kategori distandarkan dan record duplikat dihapus, dapat diperoleh nilai:

| Atribut yang Diperbaiki | Kelompok | Nilai Median |
|---|---|---:|
| Umur N007 | Menikah | 39 |
| Pendapatan N008 | Belum Menikah | 8,5 |
| LamaKerja N013 | Menikah | 13 |
| Jumlah Pinjaman N018 | Belum Menikah | 82,5 |

> Nilai di atas merupakan **asumsi imputasi untuk latihan**, bukan koreksi yang telah diverifikasi terhadap sumber data asli.

Dalam praktik nyata, verifikasi terhadap data sumber tetap menjadi pilihan utama sebelum melakukan imputasi.

---

## 9. Dataset Final Setelah Pembersihan

Setelah:

- menghapus satu record N019 yang duplikat,
- menstandarkan nilai `StatusNikah`,
- memperbaiki missing value,
- dan melakukan imputasi pada data error / outlier,

dataset akhir memiliki **19 record dan 7 atribut**.

| ID | Umur | Pendapatan | StatusNikah | LamaKerja | Pinjaman | Kredit Macet |
|---|---:|---:|---|---:|---:|---|
| N001 | 35 | 12 | Menikah | 10 | 100 | Tidak |
| N002 | 42 | 18 | Menikah | 15 | 150 | Tidak |
| N003 | 29 | 8 | Belum Menikah | 4 | 80 | Ya |
| N004 | 38 | 14 | Menikah | 12 | 120 | Tidak |
| N005 | 45 | 20 | Menikah | 18 | 200 | Tidak |
| N006 | 31 | 9 | Belum Menikah | 5 | 90 | Ya |
| N007 | **39** | 15 | Menikah | 20 | 130 | Tidak |
| N008 | 27 | **8,5** | Belum Menikah | 2 | 75 | Ya |
| N009 | 34 | 11 | **Menikah** | 8 | 110 | Tidak |
| N010 | 40 | 16 | Menikah | 14 | 140 | Tidak |
| N011 | 25 | 7 | **Belum Menikah** | 1 | 60 | Ya |
| N012 | 36 | 13 | Menikah | 11 | 115 | Tidak |
| N013 | 44 | 19 | Menikah | **13** | 170 | Tidak |
| N014 | 33 | 10 | Belum Menikah | 6 | 95 | Ya |
| N015 | 39 | 15 | Menikah | 13 | 125 | Tidak |
| N016 | 28 | 9 | Belum Menikah | 3 | 85 | Ya |
| N017 | 41 | 17 | **Menikah** | 16 | 155 | Tidak |
| N018 | 30 | 8 | Belum Menikah | 5 | **82,5** | Ya |
| N019 | 37 | 14 | Menikah | 9 | 130 | Tidak |

Nilai yang dicetak **tebal** merupakan nilai yang berubah setelah proses pembersihan.

### Ringkasan Dataset Final

- **Jumlah record:** 19
- **Jumlah atribut:** 7
- **Missing value tersisa:** 0
- **Duplikasi tersisa:** 0
- **Kategori StatusNikah:** sudah konsisten

> Pada proses machine learning yang sebenarnya, nilai median untuk imputasi sebaiknya dihitung **hanya dari data train**, setelah train-test split dilakukan, untuk menghindari **data leakage**.

---

# E. Laporan Kualitas Data

## 10. Ringkasan Laporan Kualitas Data

| Jenis Masalah | Jumlah Kasus | Lokasi Data | Rekomendasi |
|---|---:|---|---|
| Missing Value | 1 | N008 — Pendapatan | Imputasi median |
| Inkonsistensi | 3 | N009, N011, N017 — StatusNikah | Standarisasi kategori |
| Duplikasi | 1 | N019 | Hapus satu record duplikat |
| Outlier / Data Error | 3 | N007 — Umur, N013 — LamaKerja, N018 — Pinjaman | Verifikasi data asli; jika tidak tersedia, lakukan koreksi atau imputasi |
| **Total** | **8** | | |

---

# Kesimpulan

Berdasarkan pemeriksaan terhadap dataset awal yang terdiri dari **20 record dan 7 atribut**, ditemukan **8 kasus masalah kualitas data**, yaitu:

- **1 missing value**
- **3 inkonsistensi kategori**
- **1 duplikasi**
- **3 outlier / data error**

Masalah tersebut dapat memengaruhi kualitas model klasifikasi karena dapat menyebabkan bias, kesalahan representasi kategori, gangguan preprocessing, maupun perubahan distribusi data.

Setelah dilakukan:

1. standarisasi kategori,
2. penghapusan satu record duplikat,
3. penanganan missing value,
4. serta contoh imputasi terhadap nilai numerik yang tidak valid,

diperoleh dataset akhir dengan **19 record dan 7 atribut** yang lebih bersih dan konsisten untuk digunakan pada tahap pemodelan.
