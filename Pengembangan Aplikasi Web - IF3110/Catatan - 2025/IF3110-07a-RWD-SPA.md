---
title: "IF3110 - Responsive Web Design & Single Page Application"
aliases:
  - "IF3110 07a - Modern Web Frontend"
course: "IF3110 Web-Based Application Development"
topic: "07a"
tags: [IF3110, UTS, RWD, SPA, SSR, SSG, ISR, Frontend]
source: "IF3110-07a-RWD-SPA.pdf"
---

# IF3110 — Modern Web Frontend: RWD & SPA

> [!abstract] Gambaran Materi
> Materi ini membahas perkembangan web frontend, **Responsive Web Design (RWD)**, pendekatan **Mobile First**, perbedaan **Single Page Application (SPA)** dengan web tradisional, serta strategi rendering **CSR, SSR, SSG, dan ISR**. Bagian akhir membahas hydration, masalah hydration mismatch, dan praktik pengembangan frontend modern.
>
> **Sumber utama:** `IF3110-07a-RWD-SPA.pdf` (43 halaman). Diagram Mermaid dan contoh kode di bawah adalah **penjelas konsep berdasarkan slide**, bukan salinan kode atau diagram sumber.

---

# BAGIAN A — EVOLUSI MODERN WEB FRONTEND

## 1. Perkembangan Web Frontend

Frontend web awalnya berfokus pada halaman HTML statis. Seiring perkembangan browser, JavaScript, CSS, AJAX, perangkat mobile, serta framework modern, website berevolusi menjadi aplikasi yang interaktif.

| Periode | Perkembangan menurut slide |
|---|---|
| 1990–1991 | Website pertama berbasis HTML statis |
| 1995–1996 | JavaScript dan CSS menambah interaktivitas dan styling |
| 2005 | AJAX memungkinkan pengambilan data tanpa full reload |
| 2006 | jQuery mempermudah JavaScript lintas-browser |
| 2007 | Penggunaan web pada smartphone mulai meluas |
| 2010 | Responsive Web Design dan SPA framework awal seperti AngularJS |
| 2013–2014 | React, Vue, dan standardisasi HTML5 |
| 2015–2016 | Progressive Web App, Next.js, dan konsep micro-frontend |
| 2023–sekarang | Hybrid rendering, server components, dan AI-assisted development |

Perkembangan tersebut membuat frontend tidak lagi sekadar halaman statis, tetapi bagian aplikasi yang juga mengelola state, navigasi, dan pengalaman pengguna. *(Slide 2)*

## 2. Apa yang Berbeda pada Frontend Modern?

Menurut slide, perubahan utamanya meliputi:

- **User Experience (UX)** menjadi fokus: halaman diharapkan cepat, halus, dan mudah digunakan.
- **Interaktivitas meningkat:** website dapat terasa seperti aplikasi native.
- **Multi-device:** satu website dapat menyesuaikan layout untuk smartphone, tablet, dan desktop.
- **Reusable components:** UI dibangun dari komponen, bukan selalu memanipulasi DOM secara manual.
- **App-like capabilities:** beberapa web app dapat dipasang dan mendukung kondisi offline.
- **Inklusivitas:** aplikasi dirancang untuk berbagai kemampuan pengguna, bahasa, perangkat, dan budaya.

Materi juga memperkenalkan RWD, SPA, SSR, accessibility, PWA, i18n/l10n, real-time web app (WebSocket/SSE), WebAssembly, dan WebAuthn. Namun fokus pembahasan rinci PDF ini adalah **RWD dan SPA serta strategi rendering**. *(Slide 3–4)*

---

# BAGIAN B — RESPONSIVE WEB DESIGN (RWD)

## 3. Apa itu Responsive Web Design?

**Responsive Web Design (RWD)** adalah pendekatan mengembangkan website agar layout dapat menyesuaikan **viewport** pengguna, termasuk ketika website dibuka pada berbagai ukuran layar. Slide menekankan penggunaan **CSS Media Queries** sebagai salah satu mekanisme utama.

Tanpa RWD, tampilan yang nyaman pada desktop bisa menjadi sangat kecil, terlalu lebar, atau memerlukan scroll horizontal pada smartphone.

```mermaid
flowchart TD
    A["Satu Website"] --> B{"Lebar Viewport"}
    B -->|"Layar kecil"| C["Layout Mobile: satu kolom"]
    B -->|"Layar menengah"| D["Layout Tablet: fleksibel"]
    B -->|"Layar besar"| E["Layout Desktop: beberapa kolom"]
```

> [!important]
> RWD bukan berarti membuat tiga website terpisah. **Konten/aplikasinya dapat sama, tetapi susunan tampilan berubah berdasarkan karakteristik viewport.**

*(Slide 5–8, termasuk contoh tampilan Dribbble pada ukuran layar berbeda.)*

## 4. Mengapa RWD Dibutuhkan?

Slide menyebut bertambahnya pengguna smartphone, banyaknya variasi resolusi dan mobile browser, serta kebutuhan menjangkau lebih banyak pengguna sebagai alasan RWD penting.

Contohnya, menu navigasi yang cocok disusun horizontal pada desktop mungkin perlu berubah menjadi menu vertikal atau ringkas pada smartphone. Perubahan semacam ini meningkatkan kegunaan tanpa menghilangkan fungsi utama aplikasi. *(Slide 7–8)*

## 5. Mobile First Approach

**Mobile First** berarti mulai merancang dari kebutuhan layar kecil terlebih dahulu, lalu memperluas layout dan kemampuan ketika ruang layar bertambah.

```mermaid
flowchart LR
    A["Mobile: konten inti"] --> B["Tablet: tambah ruang dan variasi layout"]
    B --> C["Desktop: manfaatkan layar yang lebih luas"]
```

Slide merekomendasikan **Mobile First** dan **Progressive Enhancement** dibanding pola tradisional **Graceful Degradation**.

| Pendekatan | Cara berpikir |
|---|---|
| **Progressive Enhancement** | Mulai dari pengalaman inti yang dapat digunakan, kemudian meningkatkan pengalaman jika kemampuan perangkat mendukung |
| **Graceful Degradation** | Mulai dari pengalaman yang kaya, lalu mengurangi kemampuan/tampilan untuk lingkungan dengan keterbatasan |

Pada Mobile First, prioritas utama bukan mengecilkan seluruh komponen desktop, tetapi memastikan pengalaman penting sudah bekerja pada perangkat dengan ruang terbatas. *(Slide 9)*

## 6. Responsive Layout Tidak Otomatis Berarti Responsive Content

Slide menekankan bahwa **website yang responsif belum tentu memiliki konten yang sesuai untuk mobile**.

Sebelum menentukan layout, pengembang perlu memahami:

- tujuan website;
- siapa penggunanya;
- data apa yang ingin mereka akses;
- konteks atau lokasi penggunaan;
- kemampuan perangkat, seperti ukuran layar, resolusi, kepadatan piksel, dan informasi warna.

Contoh: halaman katalog desktop menampilkan banyak filter sekaligus, tetapi pada mobile sebaiknya konten utama dan aksi pencarian menjadi prioritas, sementara filter dapat ditempatkan dalam panel yang dapat dibuka. *(Slide 10–11)*

---

# BAGIAN C — VIEWPORT, DPR, DAN RESPONSIVE CSS

## 7. Apa itu Viewport?

**Viewport** adalah area halaman web yang terlihat pada layar perangkat, tidak termasuk bagian UI browser seperti toolbar. Browser menghitung layout CSS berdasarkan ukuran viewport yang digunakan.

Slide memperlihatkan bahwa tanpa konfigurasi viewport, halaman pada perangkat mobile dapat menggunakan lebar layout virtual seperti desktop sehingga konten terlihat mengecil. Dengan konfigurasi yang tepat, layout dapat menggunakan lebar CSS yang sesuai perangkat. *(Slide 12–13)*

## 8. Viewport Meta Tag

Contoh yang perlu dipahami:

```html
<head>
  <meta
    name="viewport"
    content="width=device-width, initial-scale=1"
  >
</head>
```

Maknanya:

- `width=device-width`: lebar viewport mengikuti lebar perangkat dalam CSS pixel;
- `initial-scale=1`: skala awal ditentukan sebagai 1.

> [!important]
> Viewport meta tag membantu CSS responsive bekerja sesuai ukuran perangkat. Tanpanya, media query dan layout mobile dapat berperilaku berbeda dari yang diharapkan.

## 9. CSS Pixel dan Device Pixel Ratio (DPR)

Slide memperkenalkan **Device Pixel Ratio (DPR)** untuk menjelaskan hubungan CSS pixel dan physical screen pixel.

Sebagai ilustrasi konseptual, satu CSS pixel dapat dipetakan ke beberapa physical pixel menurut DPR perangkat.

```mermaid
flowchart LR
    A["1 CSS pixel"] --> B{"Device Pixel Ratio"}
    B -->|"DPR 1"| C["1 x 1 physical pixel"]
    B -->|"DPR 2"| D["2 x 2 physical pixels"]
    B -->|"DPR 3"| E["3 x 3 physical pixels"]
```

**Jangan menyamakan** lebar CSS viewport dengan jumlah physical pixel panel. Keduanya berkaitan tetapi tidak identik. *(Slide 12)*

## 10. CSS Media Queries

Media query memungkinkan aturan CSS hanya diterapkan saat suatu kondisi terpenuhi.

```css
/* Basis mobile */
.container {
  display: grid;
  grid-template-columns: 1fr;
  gap: 1rem;
}

/* Mulai lebih lebar */
@media (min-width: 768px) {
  .container {
    grid-template-columns: repeat(2, 1fr);
  }
}

@media (min-width: 1200px) {
  .container {
    grid-template-columns: repeat(3, 1fr);
  }
}
```

Pada layar kecil, item tersusun satu kolom. Pada layar lebih lebar, jumlah kolom bertambah. Nilai breakpoint pada contoh hanyalah **ilustrasi**, bukan aturan wajib dari slide.

## 11. Flexbox dan Grid dalam RWD

Slide mengidentifikasi tiga strategi implementasi RWD: **media queries, CSS Flexbox, dan CSS Grid**.

| Teknologi | Tujuan utama | Contoh penggunaan |
|---|---|---|
| Media Queries | Mengubah aturan berdasarkan kondisi viewport | Perubahan jumlah kolom pada breakpoint |
| Flexbox | Mengatur komponen secara **satu dimensi** | Navbar, toolbar, jajaran tombol |
| Grid | Mengatur layout **dua dimensi** | Dashboard, katalog, susunan baris dan kolom |

```css
/* Flexbox */
.actions {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

/* Grid */
.products {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 1rem;
}
```

Materi juga mengingatkan bahwa **CSS Grid** bukan hal yang sama dengan *grid system* yang disediakan framework seperti Bootstrap. *(Slide 14)*

---

# BAGIAN D — SINGLE PAGE APPLICATION (SPA)

## 12. Apa itu SPA?

**Single Page Application (SPA)** adalah web application yang memperbarui halaman saat ini secara dinamis, alih-alih meminta browser memuat dokumen HTML baru secara penuh untuk setiap navigasi.

Tujuannya adalah transisi yang lebih cepat dan pengalaman yang terasa lebih mirip aplikasi native. Slide memberikan contoh kategori aplikasi seperti Gmail, Drive, Docs, Facebook, dan Instagram. *(Slide 15–16)*

## 13. SPA vs Traditional Multi-Page Application (MPA)

```mermaid
flowchart LR
    subgraph MPA["Traditional MPA"]
        M1["Klik navigasi"] --> M2["Request dokumen baru"]
        M2 --> M3["Server mengirim HTML"]
        M3 --> M4["Browser mengganti dokumen"]
    end
    subgraph SPA["Client-rendered SPA"]
        S1["Klik navigasi"] --> S2["Client Router"]
        S2 --> S3["Ambil data bila perlu"]
        S3 --> S4["Update view pada dokumen yang sama"]
    end
```

Perbandingan dari slide 18:

| Aspek | Traditional / MPA | Client-rendered SPA |
|---|---|---|
| Respons navigasi | Umumnya dokumen HTML baru | Sering berupa data untuk view selanjutnya |
| Pembangunan UI | Sering memakai server template | Browser menjalankan application code |
| Routing | Server menentukan document path | Client router menentukan view path |
| Navigasi | Dokumen diganti | View diperbarui dalam dokumen |
| Memory saat navigasi | Umumnya reset | Application memory dapat bertahan |
| Pemisahan API | Opsional | Umum digunakan |

> [!important]
> **SPA dan AJAX bukan hal yang sama.** AJAX/Fetch adalah teknik meminta data tanpa full reload; SPA adalah pola arsitektur/navigasi aplikasi yang dapat memanfaatkan teknik tersebut.

## 14. Keuntungan SPA

Slide menyebut beberapa kelebihan:

- resource utama HTML/CSS/JavaScript sering hanya dimuat pada awal;
- navigasi berikutnya dapat terasa cepat;
- network dan DOM lebih mudah diamati melalui developer tools;
- backend/API dapat dipakai kembali untuk client lain;
- dapat dikombinasikan dengan caching dan penyimpanan lokal.

Kelebihan ini bergantung pada implementasi. SPA yang memuat bundle terlalu besar atau melakukan banyak request tetap dapat terasa lambat. *(Slide 19)*

## 15. Kekurangan dan Risiko SPA

Menurut slide:

- memerlukan perhatian khusus terhadap SEO;
- initial download dapat berat akibat JavaScript/framework;
- biasanya sangat bergantung pada JavaScript aktif;
- kerentanan **XSS** pada client tetap perlu ditangani;
- memory leak dapat menurunkan kinerja pada pemakaian panjang.

Misalnya, setelah pengguna membuka beberapa halaman dalam satu SPA, listener atau resource yang tidak dibersihkan dapat terus tertahan di memory. Karena dokumen tidak selalu dimuat ulang, kesalahan semacam ini dapat menumpuk. *(Slide 20)*

---

# BAGIAN E — POLA DAN TEKNOLOGI SPA

## 16. Fragment (`#`) dan History API

Materi menyebut dua cara terkait navigasi:

**Document hashes / URI fragments** memakai bagian seperti `#profile` untuk menunjuk bagian/state tertentu pada dokumen.

**History API** dapat mengubah URL/history browser tanpa memaksa full page reload.

```javascript
// Contoh sederhana History API
history.pushState({}, "", "/products");
```

History API memudahkan navigasi client-side menggunakan URL yang terlihat seperti path biasa. Aplikasi tetap perlu menangani refresh langsung ke path tersebut dengan benar. *(Slide 21)*

## 17. AJAX, WebSocket, dan Server-Sent Events

Teknologi yang berkaitan dengan interaksi SPA:

| Teknologi | Pola komunikasi |
|---|---|
| AJAX (`XMLHttpRequest` / Fetch) | Client meminta data melalui HTTP, lalu memperbarui UI |
| WebSocket | Komunikasi dua arah pada connection yang dipertahankan |
| Server-Sent Events (SSE) | Server mengirim update/event secara berkelanjutan ke browser |

Materi menyajikannya sebagai teknik yang dapat mendukung frontend dinamis, bukan bahwa setiap SPA harus memakai semuanya. *(Slide 21)*

## 18. Micro-frontend, Code Splitting, dan Lazy Loading

Slide memperkenalkan:

- **Micro-frontend:** memisahkan aplikasi frontend besar menjadi module yang dapat dikembangkan dan di-deploy secara lebih independen.
- **Code splitting:** memecah JavaScript menjadi beberapa bagian.
- **Lazy loading:** memuat route/component ketika benar-benar diperlukan.

Contoh sederhana pada React:

```jsx
import { lazy, Suspense } from "react";

const Reports = lazy(() => import("./Reports"));

function App() {
  return (
    <Suspense fallback={<p>Memuat...</p>}>
      <Reports />
    </Suspense>
  );
}
```

Contoh ini merupakan ilustrasi penerapan lazy import, bukan kode yang tercetak pada PDF.

---

# BAGIAN F — STRATEGI RENDERING

## 19. Empat Strategi Rendering

Slide membahas:

1. **CSR — Client-Side Rendering**
2. **SSR — Server-Side Rendering**
3. **SSG — Static Site Generation**
4. **ISR — Incremental Static Regeneration**

Perbedaan utamanya adalah **kapan dan di mana HTML dibentuk**, bagaimana kesegaran data dijaga, dan berapa banyak pekerjaan yang terjadi pada client/server. *(Slide 22)*

## 20. Client-Side Rendering (CSR)

**CSR** berarti browser membentuk sebagian besar tampilan menggunakan JavaScript. Server umumnya mengirim shell HTML dan script, lalu browser menjalankan aplikasi dan mengambil data jika dibutuhkan.

```mermaid
sequenceDiagram
    participant C as Browser
    participant S as Server
    C->>S: Request halaman
    S-->>C: HTML shell + JavaScript
    Note over C: Jalankan JavaScript
    C->>S: Request data API
    S-->>C: Data untuk halaman
    Note over C: Render UI pada browser
```

Kelebihan: pengalaman interaktif dan navigasi setelah aplikasi dimuat dapat cepat. Tantangan yang ditekankan slide: konten baru tersedia setelah script dijalankan dan data dimuat, sehingga dapat berdampak pada initial experience/SEO. *(Slide 23–24)*

## 21. Server-Side Rendering (SSR)

**SSR** membentuk HTML di server saat request datang. Browser mendapatkan HTML yang sudah berisi konten, lalu JavaScript dapat melakukan **hydration** supaya halaman interaktif.

```mermaid
sequenceDiagram
    participant C as Browser
    participant S as Server
    C->>S: Request halaman
    Note over S: Fetch data dan render HTML
    S-->>C: HTML sudah berisi konten
    Note over C: Konten dapat ditampilkan
    C->>S: Ambil JavaScript
    S-->>C: Bundle JavaScript
    Note over C: Hydration dan event handler aktif
```

**Manfaat SSR menurut slide:**

- Konten awal dapat dibaca tanpa harus menunggu JavaScript menyusun seluruh halaman.
- Crawler/search engine/social bot dapat memperoleh HTML berisi konten.
- Data bisa diambil di server sebelum HTML dikirim.

**Kekurangan SSR menurut slide:**

- server menjalankan rendering dan sering mengakses database per request;
- waktu sebelum byte pertama diterima (**TTFB**) dapat lebih lama jika server menunggu pemrosesan;
- UI dapat terlihat lebih dulu tetapi belum interaktif sampai hydration selesai;
- caching halaman dinamis lebih kompleks.

*(Slide 24–25, 29–30)*

## 22. Hydration

**Hydration** adalah proses menjadikan HTML hasil server rendering dapat berinteraksi dengan logic JavaScript di browser.

Slide menjelaskan empat langkah:

1. **DOM matching:** framework mencocokkan HTML yang sudah ada dengan struktur yang diharapkan.
2. **Event listener attachment:** handler untuk klik, input, submit, dan sebagainya dipasang.
3. **State initialization:** state aplikasi diinisialisasi, sering dari data yang disediakan saat server render.
4. **Reconciliation:** framework menangani perbedaan struktur/output yang ditemukan.

```mermaid
flowchart TD
    A["SSR menghasilkan HTML"] --> B["Browser menampilkan konten"]
    B --> C["JavaScript dimuat"]
    C --> D["DOM matching"]
    D --> E["Attach event listeners"]
    E --> F["Initialize state"]
    F --> G["Halaman interaktif"]
```

> [!important]
> **Halaman terlihat** belum tentu berarti **halaman sudah interaktif**. Perbedaan ini menjelaskan mengapa hydration menjadi bagian penting pada aplikasi yang memakai SSR.

*(Slide 25–26)*

## 23. Hydration Mismatch

**Hydration mismatch** terjadi ketika HTML hasil render server tidak sama dengan struktur yang diharapkan browser saat render awal.

Penyebab yang diberikan slide:

- Nilai tidak deterministik: `Date.now()`, `new Date()`, `Math.random()`, generated ID.
- Browser-only API dipakai ketika melakukan initial rendering: `window`, `localStorage`, `navigator`, screen size.
- HTML nesting tidak valid: contoh `<div>` di dalam `<p>` yang diubah oleh parser browser.
- Perbedaan locale/timezone server dan browser, misalnya format tanggal di UTC dan WIB.

Dampaknya, bergantung framework/versi, dapat berupa warning/error, layout shift, flicker, hingga client merender ulang bagian halaman dan menghilangkan sebagian keuntungan SSR. *(Slide 27–28)*

**Ilustrasi masalah:**

```jsx
// Nilai ini bisa berbeda saat server dan browser merender
function Clock() {
  return <p>{new Date().toLocaleTimeString()}</p>;
}
```

Untuk menghindari ketidaksesuaian, slide menyarankan data khusus browser dirender **setelah mounting** dan HTML awal dijaga konsisten. *(Slide 42)*

---

# BAGIAN G — SSG DAN ISR

## 24. Static Site Generation (SSG)

**SSG** menghasilkan HTML saat proses **build**, sebelum pengunjung datang. File HTML, CSS, dan JavaScript lalu dapat disajikan oleh web server atau CDN.

```mermaid
flowchart LR
    A["Konten: Markdown / CMS / API"] --> C["Build / Static Site Generator"]
    B["Template / Components"] --> C
    C --> D["HTML + CSS + JavaScript"]
    D --> E["Deploy ke Server / CDN"]
    E --> F["Pengunjung menerima file siap pakai"]
```

**Kelebihan:** server tidak perlu merender seluruh HTML ulang pada setiap request; cocok untuk konten yang dapat dibangun di awal.

**Hal yang perlu diperhatikan menurut slide:**

- **Stale content:** perubahan CMS/database belum muncul sampai rebuild.
- **Build time:** jumlah halaman besar dapat memperpanjang proses build.
- **Cache:** CDN/browser mungkin masih memiliki versi lama; pengelolaan cache perlu diperhatikan.

*(Slide 31–33)*

## 25. Incremental Static Regeneration (ISR)

**ISR** menggabungkan gagasan SSG dan SSR. Halaman dapat disajikan sebagai HTML statis, kemudian **diregenerasi setelah deployment** tanpa rebuild seluruh website.

Slide memperlihatkan mekanisme *stale-while-revalidate*: halaman lama dapat diberikan kepada pengunjung yang memicu proses regeneration setelah batas revalidasi tercapai; versi baru disimpan dan digunakan pada request berikutnya.

```mermaid
flowchart TD
    A["Pengunjung meminta halaman"] --> B{"Cache masih valid?"}
    B -->|"Ya"| C["Kirim HTML dari cache"]
    B -->|"Tidak"| D["Kirim versi lama yang tersedia"]
    D --> E["Regenerasi halaman di background"]
    E --> F{"Regenerasi berhasil?"}
    F -->|"Ya"| G["Perbarui cache dengan versi baru"]
    F -->|"Tidak"| H["Versi lama tetap tersedia; catat error"]
```

> [!important]
> ISR cocok ketika sedikit keterlambatan update masih dapat diterima. **Menurut slide, pengunjung pertama setelah masa cache berakhir masih bisa melihat konten lama.** Oleh karena itu, jangan mengandalkannya jika semua pengunjung wajib melihat data paling mutakhir.

Masalah lain menurut slide: sulit melacak versi yang dilihat user dan kegagalan regeneration dapat tidak terlihat, sehingga logging/monitoring tetap diperlukan. *(Slide 34–37; visual proses pada slide 35–36)*

## 26. Perbandingan CSR, SSR, SSG, dan ISR

| Aspek | CSR | SSR | SSG | ISR |
|---|---|---|---|---|
| HTML utama dibuat | Di browser saat runtime | Di server per request | Saat build | Saat build lalu regenerasi |
| Freshness data | Dapat mengambil data terkini dari client | Data dapat diambil setiap request | Sampai build berikutnya | Dalam batas revalidasi |
| Beban server untuk rendering | Rendah; API tetap bekerja | Relatif tinggi | Sangat rendah | Regenerasi sesekali |
| HTML untuk crawler | Sering butuh pemrosesan JS | Langsung tersedia | Langsung tersedia | Langsung tersedia |
| Personalization | Relatif mudah di client | Bisa dirender per user | Lebih sulit pada HTML statis | Lebih sulit pada HTML statis |
| Tantangan utama | Initial load/SEO | Server cost, TTFB, hydration | Konten usang, build time | Cache dan stale content |

Tabel ini merangkum perbandingan pada **slide 38**. Angka performa dan kemampuan SEO nyata tetap bergantung pada implementasi, sehingga jangan menafsirkan tabel sebagai hukum mutlak.

## 27. Memilih Rendering Strategy

Cara berpikir praktis yang mengikuti pertimbangan slide:

```mermaid
flowchart TD
    A["Kebutuhan halaman"] --> B{"Konten utama perlu HTML siap baca?"}
    B -->|"Tidak selalu"| C["Pertimbangkan CSR"]
    B -->|"Ya"| D{"Konten harus diperbarui setiap request?"}
    D -->|"Ya"| E["Pertimbangkan SSR"]
    D -->|"Tidak"| F{"Perlu pembaruan pascadeploy tanpa full rebuild?"}
    F -->|"Tidak"| G["Pertimbangkan SSG"]
    F -->|"Ya"| H["Pertimbangkan ISR"]
```

Diagram ini adalah **alat belajar untuk membandingkan trade-off**, bukan algoritma baku pemilihan framework. Materi juga memperkenalkan **hybrid rendering**, yaitu penggabungan beberapa strategi sesuai kebutuhan halaman. *(Slide 22, 38, 42)*

---

# BAGIAN H — BEST PRACTICES

## 28. Lazy Loading per Route

Slide menyarankan memisahkan kode berdasarkan route dan hanya memuat kode halaman ketika halaman tersebut dikunjungi.

Tujuannya mencegah user harus mengunduh seluruh kode aplikasi untuk mengakses satu halaman. Pada framework yang mendukungnya, dynamic import dapat dipakai untuk pemuatan bertahap. *(Slide 40)*

## 29. Tangani Loading, Error, dan Empty State

UI yang baik tidak hanya merancang kondisi ketika data berhasil muncul. Setidaknya ada tiga kondisi lain yang perlu dirancang:

| Kondisi | Tampilan yang sesuai |
|---|---|
| **Loading** | Skeleton/progress indicator |
| **Error** | Pesan masalah dan tindakan pemulihan bila tersedia |
| **Empty** | Pesan bahwa data kosong, bukan halaman yang terlihat rusak |

```mermaid
flowchart TD
    A["Mulai fetch data"] --> B["Loading / Skeleton"]
    B --> C{"Hasil request"}
    C -->|"Error"| D["Tampilkan error"]
    C -->|"Sukses, kosong"| E["Tampilkan empty state"]
    C -->|"Sukses, ada data"| F["Tampilkan konten"]
```

Slide 41 menampilkan referensi visual **skeleton loading** dan **empty cart state**, sebagai contoh bahwa kedua kondisi tersebut perlu didesain secara sengaja.

## 30. Lindungi Secret pada Client

Slide mengingatkan bahwa data yang dikirim ke client component/JavaScript browser dapat dilihat user melalui tools/browser. Oleh karena itu, secret backend tidak boleh ditempatkan dalam bundle frontend. *(Slide 40)*

## 31. Rekomendasi Saat Menggunakan SSR/SSG/ISR

Slide merangkum dua praktik penting:

1. **Kirim hanya data yang dibutuhkan client**, terutama pada proses server rendering/hydration.
2. **Render nilai yang hanya tersedia di browser setelah mounting**, sehingga initial server/client rendering tidak mudah mismatch.

Ini berhubungan langsung dengan masalah performance dan hydration mismatch. *(Slide 42)*

## 32. Framework yang Ditampilkan pada Slide

Slide 43 menampilkan contoh ekosistem frontend: **React, SvelteKit, Vue.js, Next.js, Gatsby, dan NuxtJS**. Materi tidak memberikan pembahasan rinci API masing-masing framework; karena itu poin yang perlu diingat adalah adanya beberapa pilihan tools untuk membangun UI serta menerapkan strategi rendering.

---

# 33. Hubungan Seluruh Materi

```mermaid
flowchart TD
    A["Modern Web Frontend"] --> B["Responsive Web Design"]
    A --> C["Single Page Application"]
    A --> D["Rendering Strategies"]
    B --> E["Mobile First + Viewport"]
    E --> F["Media Queries / Flexbox / Grid"]
    C --> G["Client Routing + Dynamic View"]
    G --> H["Fetch / AJAX / Realtime"]
    D --> I["CSR"]
    D --> J["SSR + Hydration"]
    D --> K["SSG"]
    D --> L["ISR"]
    J --> M["Hydration Mismatch"]
    K --> N["Build / Cache"]
    L --> N
```

---

# 34. Yang Perlu Diingat untuk UTS

> [!important] Poin Inti
> 1. Evolusi dari website statis ke frontend interaktif.
> 2. Pengertian **RWD** dan alasan kebutuhan multi-device.
> 3. **Mobile First** dan **Progressive Enhancement vs Graceful Degradation**.
> 4. **Responsive content** berbeda dari responsive layout.
> 5. **Viewport meta tag**, CSS pixel, dan DPR.
> 6. **Media Queries, Flexbox, Grid**, termasuk perbedaan satu vs dua dimensi.
> 7. **SPA vs MPA:** routing, dokumen, UI construction, state lifetime.
> 8. Keuntungan dan risiko SPA.
> 9. History API, AJAX, WebSocket, SSE, lazy loading.
> 10. **CSR vs SSR vs SSG vs ISR:** kapan dan di mana HTML dibuat.
> 11. **Hydration** dan langkah-langkahnya.
> 12. Penyebab **hydration mismatch** dan akibatnya.
> 13. **SSG stale content** dan **ISR stale-while-revalidate**.
> 14. **Loading, error, empty state**, skeleton, secret pada client.

## 35. Mini Latihan

1. Mengapa responsive layout tidak otomatis berarti responsive content?
2. Apa fungsi meta tag `viewport` dan apa hubungan DPR dengan CSS pixel?
3. Apa perbedaan utama SPA dan MPA saat user berpindah halaman?
4. Jelaskan alur **CSR**, **SSR**, **SSG**, dan **ISR** dengan fokus pada waktu pembuatan HTML.
5. Mengapa SSR memerlukan hydration pada interface yang interaktif?
6. Bagaimana `new Date()` dapat menyebabkan hydration mismatch?
7. Mengapa pengunjung pertama setelah cache expiry pada ISR masih dapat melihat versi lama?
8. Apa fungsi skeleton loading dan empty state dalam UX?

---

> [!summary] Kesimpulan
> **RWD** menjawab bagaimana UI menyesuaikan perangkat, **SPA** menjawab bagaimana aplikasi menavigasi dan memperbarui view, sementara **CSR/SSR/SSG/ISR** menjawab di mana dan kapan HTML dibentuk. Ketiganya saling berkaitan tetapi bukan konsep yang sama.
