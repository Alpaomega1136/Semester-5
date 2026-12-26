---
title: "IF3110 - Web Accessibility"
aliases:
  - "IF3110 07b - Aksesibilitas Web"
course: "IF3110 Web-Based Application Development"
topic: "07b"
tags: [IF3110, UTS, WebAccessibility, WCAG, POUR, ARIA, A11y]
source: "IF3110-07b-Web-Accessibility.pdf"
---

# IF3110 — Web Accessibility

> [!abstract] Gambaran Materi
> **Web Accessibility** berarti website, tools, dan teknologi web dirancang agar bisa digunakan oleh orang dengan beragam disabilitas dan keterbatasan. Materi membahas alasan pentingnya aksesibilitas, inisiatif dan standar W3C, prinsip **POUR**, serta best practices untuk konten, struktur HTML, visual design, keyboard, form, media, dan assistive technology.
>
> **Sumber utama:** `IF3110-07b-Web-Accessibility.pdf` (12 halaman). Diagram Mermaid dan contoh HTML/CSS di bawah adalah **ilustrasi untuk memahami konsep slide**.

---

# BAGIAN A — KONSEP WEB ACCESSIBILITY

## 1. Apa itu Web Accessibility?

**Web Accessibility (a11y)** adalah praktik merancang dan mengembangkan website sehingga orang dengan disabilitas juga dapat mengakses konten dan menggunakan fiturnya.

Materi menyebut berbagai kelompok keterbatasan yang berkaitan dengan akses web:

- **Auditory:** berkaitan dengan pendengaran.
- **Cognitive:** berkaitan dengan pemahaman/pemrosesan informasi.
- **Neurological:** berkaitan dengan fungsi neurologis.
- **Physical:** berkaitan dengan kontrol dan gerakan fisik.
- **Speech:** berkaitan dengan berbicara.
- **Visual:** berkaitan dengan penglihatan.

Contohnya, website yang hanya dapat digunakan dengan mouse mungkin sulit digunakan oleh pengguna yang mengandalkan keyboard atau switch device. *(Slide 2)*

## 2. Accessibility Tidak Hanya untuk Pengguna dengan Disabilitas

Slide menekankan bahwa desain aksesibel juga berguna untuk orang tanpa disabilitas permanen, misalnya:

- pengguna smartphone atau perangkat dengan ukuran layar berbeda;
- orang lanjut usia;
- pengguna dengan input mode berbeda;
- pengguna di tempat bising yang membutuhkan caption;
- pengguna dengan internet lambat;
- pengguna dengan keterbatasan situasional atau sementara.

Contoh: **caption** membantu pengguna dengan gangguan pendengaran, tetapi juga membantu seseorang yang menonton video di transportasi umum tanpa suara. *(Slide 2–3)*

## 3. Mengapa Accessibility Penting?

Menurut slide:

- sekitar **1 dari 6 orang** secara global hidup dengan disabilitas signifikan (angka yang dirujuk slide kepada WHO);
- keterbatasan dapat bersifat permanen, sementara, situasional, atau berkaitan dengan penuaan;
- aksesibilitas dapat membuat website lebih mudah dipakai banyak orang;
- beberapa yurisdiksi mengatur kewajiban aksesibilitas secara hukum;
- desain aksesibel mendukung akses informasi yang lebih setara.

Slide menyebut contoh regulasi **ADA** (AS), **European Accessibility Act** (Uni Eropa), dan **UU No. 8 Tahun 2016** (Indonesia). Penyebutan tersebut adalah konteks dari slide, bukan analisis kepatuhan hukum untuk suatu website tertentu. *(Slide 3)*

---

# BAGIAN B — W3C, WAI, DAN STANDAR

## 4. W3C Web Accessibility Initiative (WAI)

**WAI** merupakan inisiatif dari **W3C** yang mengembangkan guidelines, spesifikasi teknis, techniques, dan resources untuk aksesibilitas web.

Slide menyebut:

- **WCAG — Web Content Accessibility Guidelines**.
- **WAI-ARIA — Accessible Rich Internet Applications**.
- **ATAG — Authoring Tool Accessibility Guidelines**.
- **UAAG — User Agent Accessibility Guidelines**.

Tujuannya menyediakan acuan agar pembuat konten, tools, dan browser dapat mendukung pengalaman yang lebih aksesibel. *(Slide 4)*

## 5. WCAG 2.2

Materi menyebut **WCAG 2.2** sebagai pedoman penting untuk membuat konten web lebih aksesibel.

WCAG mengorganisasi prinsip aksesibilitas ke empat kelompok yang disingkat **POUR**. Slide juga menyebut **ISO/IEC 40500** sebagai standar terkait dalam konteks standardisasi aksesibilitas; untuk belajar, bedakan penyebutan standar pada slide ini dari klaim bahwa setiap versi WCAG identik dengan versi dokumen ISO tersebut. *(Slide 4–5)*

---

# BAGIAN C — PRINSIP POUR

## 6. Empat Prinsip Web Accessibility

**POUR** adalah singkatan dari:

- **P — Perceivable**
- **O — Operable**
- **U — Understandable**
- **R — Robust**

```mermaid
flowchart TD
    A["Web Accessibility - POUR"] --> P["Perceivable: informasi dapat dipersepsi"]
    A --> O["Operable: antarmuka dapat dioperasikan"]
    A --> U["Understandable: isi dan interaksi mudah dipahami"]
    A --> R["Robust: kompatibel dengan teknologi pengguna"]
```

Diagram merangkum ilustrasi **POUR** pada slide 5.

## 7. Perceivable

**Perceivable** berarti informasi dan komponen UI harus dapat dipersepsi melalui cara yang tersedia bagi pengguna.

Contoh yang berkaitan dengan slide:

- alternatif teks untuk gambar;
- caption pada video;
- transkrip pada audio;
- kontras warna cukup tinggi;
- pesan tidak hanya disampaikan melalui warna.

Jika informasi penting hanya muncul sebagai gambar tanpa `alt`, pengguna screen reader dapat kehilangan informasi tersebut.

## 8. Operable

**Operable** berarti pengguna harus bisa menjalankan control dan navigasi, termasuk ketika tidak menggunakan mouse.

Contoh:

- link dan button dapat diakses melalui keyboard;
- focus indicator terlihat;
- urutan navigasi Tab masuk akal;
- tersedia cara melewati menu berulang (*skip link*);
- pengguna memiliki cukup waktu untuk menyelesaikan tugas.

## 9. Understandable

**Understandable** berarti konten dan cara menggunakan interface dapat dipahami.

Contoh:

- instruksi dan label jelas;
- bahasa tidak berbelit-belit;
- struktur heading logis;
- pesan error menjelaskan apa yang salah dan bagaimana memperbaikinya;
- perilaku UI tidak membingungkan.

## 10. Robust

**Robust** berarti konten dibuat agar tetap dapat diinterpretasikan oleh berbagai user agent dan **assistive technology**, termasuk ketika teknologi berkembang.

Contohnya:

- menggunakan HTML semantik yang benar;
- memakai elemen native sebelum ARIA custom;
- menjaga markup kompatibel dengan screen reader dan perangkat akses lainnya.

> [!important]
> Cara mengingat POUR: **informasi dapat diterima → UI dapat dijalankan → isinya dapat dipahami → kompatibel dengan teknologi yang digunakan pengguna**.

---

# BAGIAN D — BEST PRACTICE: KONTEN DAN GAMBAR

## 11. Alternative Text (`alt`)

Slide membedakan dua kondisi:

### Gambar Bermakna

Gunakan `alt` yang menjelaskan informasi penting gambar.

```html
<img
  src="chart-sales.png"
  alt="Grafik penjualan meningkat setiap bulan dari Januari sampai April"
>
```

### Gambar Dekoratif

Gunakan `alt=""` agar gambar dekoratif tidak menambah informasi yang tidak perlu bagi pengguna screen reader.

```html
<img src="divider.png" alt="">
```

> [!important]
> Tidak semua gambar memerlukan deskripsi panjang. **Alt text harus sesuai fungsi gambar pada konteks halaman.** *(Slide 6)*

## 12. Caption dan Transcript

- **Video:** menyediakan caption membantu pengguna memahami dialog/audio.
- **Audio:** menyediakan transcript memberi alternatif berbasis teks.

Contoh ilustratif:

```html
<video controls>
  <source src="tutorial.mp4" type="video/mp4">
  <track
    kind="captions"
    src="tutorial-id.vtt"
    srclang="id"
    label="Bahasa Indonesia"
  >
</video>
```

Materi menyarankan menghindari media yang otomatis berjalan atau menyediakan kontrol untuk menghentikannya. *(Slide 6, 11)*

## 13. Teks dan Link yang Jelas

Materi menyarankan kalimat yang jelas, paragraf yang tidak terlalu panjang, serta **descriptive link text**.

Kurang informatif:

```html
<a href="annual-report.pdf">Klik di sini</a>
```

Lebih informatif:

```html
<a href="annual-report.pdf">
  Unduh laporan tahunan
</a>
```

Ketika screen reader menampilkan daftar link, pengguna dapat memahami tujuan link tanpa harus membaca seluruh paragraf. *(Slide 6)*

---

# BAGIAN E — STRUCTURE DAN SEMANTIC HTML

## 14. Gunakan Native Semantic HTML

Slide menyarankan menggunakan elemen seperti:

- `<header>`
- `<nav>`
- `<main>`
- `<button>`
- `<footer>`

Elemen native membawa peran/semantik yang dikenali browser dan assistive technology.

Contoh:

```html
<body>
  <header>
    <h1>Portal Akademik</h1>
  </header>

  <nav aria-label="Navigasi utama">
    <a href="/">Beranda</a>
    <a href="/courses">Mata Kuliah</a>
  </nav>

  <main id="main-content">
    <h2>Daftar Mata Kuliah</h2>
    <button type="button">Cari</button>
  </main>

  <footer>Informasi layanan</footer>
</body>
```

Dibanding hanya menggunakan `div` untuk setiap bagian, semantic element membuat struktur dan purpose content lebih jelas. *(Slide 7)*

## 15. Heading Hierarchy

Heading sebaiknya mengikuti struktur logis:

```mermaid
flowchart TD
    A["H1: Judul Halaman"] --> B["H2: Bagian A"]
    A --> C["H2: Bagian B"]
    B --> D["H3: Subbagian A.1"]
    B --> E["H3: Subbagian A.2"]
```

Slide memberikan contoh penggunaan **H1 → H2 → H3** tanpa melewati tingkatan sembarangan. Heading membantu pengguna memahami outline halaman dan berpindah bagian secara terstruktur. *(Slide 7)*

## 16. Language dan Page Title

Contoh:

```html
<html lang="id">
<head>
  <title>Daftar Mata Kuliah - Portal Akademik</title>
</head>
```

- `lang` membantu user agent menentukan bahasa dokumen.
- `<title>` memberikan identitas halaman yang deskriptif dan sebaiknya unik.

Keduanya merupakan praktik yang secara eksplisit disebut pada slide 7.

---

# BAGIAN F — VISUAL DESIGN

## 17. Color Contrast

Slide merekomendasikan rasio kontras minimum:

| Jenis teks | Rasio minimum yang disebut slide |
|---|---:|
| Teks normal | **4.5 : 1** |
| Teks besar | **3 : 1** |

Kontras rendah dapat membuat teks sulit dibaca, khususnya bagi pengguna dengan keterbatasan visual. Rasio yang baik membantu membedakan teks dari background. *(Slide 8)*

## 18. Jangan Menggunakan Warna sebagai Satu-satunya Informasi

Misalnya form memberikan tanda error hanya dengan border merah:

```html
<!-- Kurang informatif tanpa pesan tambahan -->
<input class="invalid">
```

Lebih jelas jika ada text:

```html
<label for="email">Email</label>
<input id="email" aria-describedby="email-error">
<p id="email-error">Masukkan alamat email yang valid.</p>
```

Dengan demikian informasi error tidak bergantung semata pada persepsi warna. *(Slide 8)*

## 19. Text Resize dan Responsive Layout

Slide menekankan:

- teks tetap dapat dibaca;
- ukuran teks dapat diperbesar hingga **200%** tanpa merusak layout;
- layout dapat digunakan pada berbagai ukuran dan orientasi layar.

Karena itu desain perlu memperhitungkan teks panjang, browser zoom, dan ruang yang terbatas, bukan hanya tampilan pada resolusi mockup. *(Slide 8)*

---

# BAGIAN G — KEYBOARD DAN NAVIGASI

## 20. Keyboard Accessibility

Slide meminta agar seluruh interactive element dapat dijangkau dan digunakan oleh berbagai metode input, termasuk keyboard.

Contoh umum:

- `Tab`: berpindah fokus antarelemen interaktif.
- `Shift + Tab`: bergerak ke belakang.
- `Enter` atau `Space`: mengaktifkan kontrol tertentu sesuai perilaku native-nya.

Menggunakan button native sering lebih baik daripada membuat `<div>` yang diberi event click, karena button sudah memiliki semantik dan behavior keyboard bawaan.

## 21. Visible Focus Indicator

Saat berpindah dengan keyboard, pengguna perlu tahu elemen mana yang sedang aktif.

```css
button:focus-visible,
a:focus-visible,
input:focus-visible {
  outline: 3px solid #175cd3;
  outline-offset: 3px;
}
```

> [!warning]
> Menghapus `outline` tanpa alternatif focus indicator dapat membuat navigasi keyboard sulit digunakan.

## 22. Logical Tab Order

Urutan focus sebaiknya mengikuti alur pembacaan/interaksi.

```mermaid
flowchart LR
    A["Link navigasi"] -->|"Tab"| B["Field nama"]
    B -->|"Tab"| C["Field email"]
    C -->|"Tab"| D["Tombol Submit"]
```

Jangan merancang urutan focus yang melompat-lompat tanpa alasan yang jelas. *(Slide 9)*

## 23. Skip to Main Content

Slide menyarankan link yang membantu pengguna keyboard melewati menu berulang.

```html
<a class="skip-link" href="#main-content">
  Lewati ke konten utama
</a>

<nav>...</nav>

<main id="main-content" tabindex="-1">
  <h1>Konten Utama</h1>
</main>
```

Ide utamanya adalah menyediakan jalur cepat dari bagian awal halaman ke konten utama, terutama jika website memiliki navigasi panjang. *(Slide 9)*

---

# BAGIAN H — FORM YANG AKSESIBEL

## 24. Hubungkan Label dengan Input

Label harus jelas dan dihubungkan ke field yang benar.

```html
<label for="student-id">NIM</label>
<input id="student-id" name="student_id" required>
```

Hubungan `for` dan `id` membantu user memahami field yang dimaksud dan membuat area label dapat berfungsi bersama input. *(Slide 10)*

## 25. Error Message yang Menjelaskan Solusi

Jika field tidak valid, sampaikan:

- **apa yang salah**;
- **bagaimana memperbaikinya**.

Contoh: “NIM harus berisi angka” lebih berguna dibanding pesan “Invalid”.

```html
<label for="nim">NIM (wajib)</label>
<input
  id="nim"
  name="nim"
  aria-invalid="true"
  aria-describedby="nim-error"
>
<p id="nim-error">Masukkan NIM menggunakan angka.</p>
```

Contoh ini menunjukkan cara memberikan hubungan antara input dan pesan error, sesuai semangat praktik form pada slide 10.

## 26. Required Field dan Grouping

Slide menyarankan menandai field wajib dengan teks, bukan hanya simbol `*` atau warna.

Untuk beberapa field yang berhubungan, gunakan `<fieldset>` dan `<legend>`:

```html
<fieldset>
  <legend>Metode kontak yang diinginkan</legend>

  <label>
    <input type="radio" name="contact" value="email">
    Email
  </label>

  <label>
    <input type="radio" name="contact" value="phone">
    Telepon
  </label>
</fieldset>
```

Grouping memberi konteks bahwa pilihan-pilihan tersebut adalah bagian dari satu pertanyaan. *(Slide 10)*

---

# BAGIAN I — ARIA, MEDIA, DAN INTERAKSI

## 27. Native HTML sebelum ARIA

Slide menekankan prinsip:

> **Gunakan elemen HTML native ketika elemen tersebut sudah memenuhi kebutuhan.**

Misalnya untuk tindakan biasa:

```html
<button type="button">Simpan</button>
```

lebih sederhana daripada membuat elemen generik dengan banyak atribut/custom keyboard logic.

**WAI-ARIA** dapat membantu memberikan semantik tambahan pada interface yang kompleks, tetapi bukan pengganti penggunaan struktur HTML yang benar. *(Slide 11)*

## 28. Media Auto-Play dan Kontrol Pengguna

Materi meminta:

- menghindari audio/video autoplay yang mengganggu;
- menyediakan cara mudah untuk pause/stop bila media diputar;
- menyediakan waktu yang cukup agar pengguna dapat membaca dan menyelesaikan tugas;
- menyediakan opsi memperpanjang batas waktu jika diperlukan.

Tujuannya menjaga pengguna tetap mengendalikan interaksi. *(Slide 11)*

## 29. Flashing Content

Slide mengingatkan menghindari konten yang berkedip **lebih dari tiga kali per detik**, karena dapat memicu kejang pada sebagian pengguna.

Karena itu animasi visual perlu dirancang dengan mempertimbangkan keselamatan serta kebutuhan pengguna, bukan sekadar efek dekoratif. *(Slide 11)*

---

# BAGIAN J — ASSISTIVE TECHNOLOGY

## 30. Contoh Teknologi Bantu

Slide terakhir menyebut beberapa **assistive technologies**:

| Teknologi | Kegunaan secara umum |
|---|---|
| **Screen Reader** | Membacakan atau menyajikan struktur/konten melalui output nonvisual |
| **Magnifier** | Memperbesar tampilan |
| **Speech Recognition** | Menggunakan pengenalan suara sebagai mode input |
| **Switch Device** | Membantu navigasi/aktivasi bagi pengguna dengan kemampuan gerak terbatas |
| **Braille Display** | Menyajikan output dalam bentuk braille elektronik |

Website yang aksesibel sebaiknya tetap dapat diinterpretasikan menggunakan tools semacam itu. *(Slide 12)*

## 31. Mengapa Semantic HTML Membantu Assistive Technology?

```mermaid
flowchart TD
    A["Developer membuat HTML semantik"] --> B["Browser membentuk struktur dan peran elemen"]
    B --> C["Assistive Technology"]
    C --> D["Pengguna mengenali heading, link, tombol, form"]
```

Misalnya tombol native memberi informasi bahwa elemen tersebut adalah **button**; pengguna screen reader tidak hanya mendengar teks tanpa memahami bahwa teks itu dapat diaktifkan.

---

# 32. Hubungan Seluruh Materi

```mermaid
flowchart TD
    A["Web Accessibility"] --> B["POUR"]
    B --> P["Perceivable"]
    B --> O["Operable"]
    B --> U["Understandable"]
    B --> R["Robust"]
    P --> P1["Alt text, caption, contrast"]
    O --> O1["Keyboard, focus, skip link"]
    U --> U1["Label, heading, pesan error"]
    R --> R1["Semantic HTML, native control, assistive tools"]
```

---

# 33. Checklist Praktis Aksesibilitas

> [!todo] Pemeriksaan Cepat pada Sebuah Halaman
> - [ ] Gambar yang bermakna mempunyai `alt` yang sesuai.
> - [ ] Gambar dekoratif tidak menambah noise untuk screen reader.
> - [ ] Video penting memiliki caption; audio memiliki alternatif transkrip.
> - [ ] Heading berurutan dan masuk akal.
> - [ ] HTML menggunakan elemen native/semantik.
> - [ ] Dokumen memiliki `lang` dan title yang deskriptif.
> - [ ] Warna bukan satu-satunya pembeda informasi.
> - [ ] Rasio kontras teks sesuai panduan yang dibahas.
> - [ ] Teks tetap dapat dibaca saat diperbesar.
> - [ ] Semua kontrol dapat dijangkau dengan keyboard.
> - [ ] Focus indicator terlihat.
> - [ ] Tab order logis dan tersedia skip link bila diperlukan.
> - [ ] Setiap input memiliki label.
> - [ ] Error form jelas, field wajib diberi keterangan.
> - [ ] ARIA digunakan ketika dibutuhkan, bukan menggantikan HTML native.
> - [ ] Media/animasi tidak memaksa atau membahayakan pengguna.

Checklist ini disusun dari **best practices slide 6–12**.

---

# 34. Yang Perlu Diingat untuk UTS

> [!important] Poin Inti
> 1. Definisi **Web Accessibility** dan ragam keterbatasan yang diakomodasi.
> 2. Accessibility juga bermanfaat untuk keterbatasan situasional/sementara.
> 3. W3C **WAI**, WCAG 2.2, WAI-ARIA, ATAG, UAAG.
> 4. Empat prinsip **POUR**: *Perceivable, Operable, Understandable, Robust*.
> 5. **Meaningful image `alt` vs decorative `alt=""`**.
> 6. **Caption** pada video dan transcript pada audio.
> 7. Link text yang deskriptif.
> 8. **Semantic HTML**, heading hierarchy, `lang`, page title.
> 9. Rasio kontras: **4.5:1 teks normal, 3:1 teks besar**.
> 10. Jangan menyampaikan makna hanya lewat warna; text resize **200%**.
> 11. Keyboard access, visible focus, logical tab order, skip link.
> 12. Label, pesan error, required field, `fieldset` dan `legend`.
> 13. Native HTML sebelum ARIA.
> 14. Autoplay, flashing content, dan time limits.
> 15. Contoh assistive technology.

## 35. Mini Latihan

1. Jelaskan prinsip **POUR** beserta satu contoh masing-masing.
2. Kapan gambar menggunakan `alt` deskriptif, dan kapan `alt=""`?
3. Mengapa teks link “Klik di sini” lebih lemah daripada link yang menyebut tujuan?
4. Apa hubungan semantic HTML dengan screen reader?
5. Mengapa focus indicator dan urutan Tab penting?
6. Apa fungsi `<label>`, `<fieldset>`, dan `<legend>` dalam form?
7. Mengapa warna saja tidak boleh menyampaikan status error?
8. Mengapa HTML `<button>` umumnya lebih baik daripada `div` dengan handler click untuk tombol?

---

> [!summary] Kesimpulan
> Accessibility bukan fitur tambahan yang baru dipikirkan setelah halaman selesai. **Konten, struktur HTML, visual design, navigasi, form, serta interaksi** harus dirancang sejak awal agar dapat digunakan oleh sebanyak mungkin orang dan berbagai assistive technologies.
