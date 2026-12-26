
# IF3110 — HTML & CSS

> [!abstract] Gambaran Materi
> HTML digunakan untuk mendeskripsikan **struktur dan isi** halaman web, sedangkan CSS menentukan **bagaimana struktur tersebut ditampilkan**. Materi berkembang dari struktur HTML dasar, selector dan cascade CSS, layout, hingga kemampuan HTML5 seperti Web Storage, WebSocket, Web Worker, dan Service Worker.

---

# BAGIAN A — HTML

## 1. Apa itu HTML?

**HTML (HyperText Markup Language)** adalah bahasa markup yang digunakan browser untuk mendeskripsikan content dan struktur halaman web.

HTML terutama menjelaskan:
- heading,
- paragraph,
- link,
- image,
- list,
- form,
- section.

Secara sederhana:

```text
HTML = struktur dan isi
CSS  = tampilan
```

---

## 2. Struktur Dokumen HTML

Contoh struktur dasar:

```html
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Contoh Halaman</title>
</head>
<body>
  <h1>Hello</h1>
  <p>Ini sebuah paragraf.</p>
</body>
</html>
```

Bagian penting:

| Bagian | Fungsi |
|---|---|
| `<!DOCTYPE html>` | Menyatakan tipe dokumen HTML |
| `<html>` | Root dokumen |
| `<head>` | Metadata dokumen |
| `<body>` | Isi utama yang ditampilkan |
| `<title>` | Judul dokumen/tab |

Materi menekankan bahwa deklarasi `DOCTYPE` membantu browser menggunakan mode HTML yang sesuai.

---

## 3. Element, Tag, dan Attribute

Contoh:

```html
<a href="https://itb.ac.id">
  Website ITB
</a>
```

- **Tag** adalah sintaks pembuka/penutup seperti `<a>` dan `</a>`.
- **Element** adalah unit lengkap yang direpresentasikan dalam dokumen/DOM.
- **Attribute** memberi informasi tambahan kepada element.

Materi secara khusus membedakan tag dengan element: tag terdapat pada source code, sementara element menjadi bagian dari document model yang diproses browser.

---

## 4. Elemen HTML Dasar

| Element | Fungsi |
|---|---|
| `<html>` | Root HTML document |
| `<head>` | Informasi dokumen |
| `<body>` | Isi dokumen |
| `<h1>` ... `<h6>` | Heading |
| `<p>` | Paragraph |
| `<div>` | Generic block section |
| `<span>` | Generic inline section |

Contoh:

```html
<div>
  <h2>Profil</h2>
  <p>
    Saya belajar
    <span>Web Development</span>.
  </p>
</div>
```

`div` sering digunakan sebagai grouping block, sedangkan `span` untuk bagian inline.

---

## 5. Block vs Inline Element

### Block-level element

Materi menjelaskan block element:
- biasanya mulai pada baris baru,
- menggunakan width yang tersedia,
- tersusun vertikal pada normal flow.

### Inline element

Inline element:
- tidak otomatis mulai pada baris baru,
- hanya mengambil width sesuai kebutuhan.

Contoh:

```html
<p>
  Halo <span>Raymond</span>
</p>
```

Perbedaan ini penting karena berhubungan langsung dengan layout dan property `display` pada CSS.

---

## 6. Link, Image, dan List

### Link

```html
<a href="https://itb.ac.id">
  Link ke ITB
</a>
```

### Image

```html
<img
  src="pusheen.gif"
  alt="Pusheen"
>
```

### Ordered List

```html
<ol>
  <li>Pertama</li>
  <li>Kedua</li>
</ol>
```

### Unordered List

```html
<ul>
  <li>HTML</li>
  <li>CSS</li>
</ul>
```

HTML tidak sekadar menampilkan teks, tetapi memberi struktur dan hubungan semantik antar-content.

---

## 7. Form

Form digunakan untuk menerima input pengguna.

```html
<form action="/submit">
  <label for="name">
    Nama:
  </label>

  <input
    id="name"
    name="fname"
    type="text"
  >

  <button type="submit">
    Submit
  </button>
</form>
```

Element form yang dibahas:
- `<input>`
- `<label>`
- `<select>`
- `<textarea>`
- `<button>`
- `<fieldset>`
- `<legend>`
- `<datalist>`
- `<output>`
- `<option>`
- `<optgroup>`

Form menjadi salah satu titik utama hubungan antara frontend dan server-side processing.

---

# BAGIAN B — CSS

## 8. Apa itu CSS?

**CSS (Cascading Style Sheets)** adalah aturan yang memberi tahu browser bagaimana element HTML harus ditampilkan.

Contoh:

```css
p {
  color: blue;
  font-size: 16px;
}
```

Sebuah rule terdiri atas:

```text
selector {
  property: value;
}
```

---

## 9. CSS dan DOM

Browser memproses HTML menjadi **DOM (Document Object Model)** yang memiliki struktur seperti tree.

HTML:

```html
<p>
  Let's use:
  <span>Cascading</span>
  <span>Style</span>
  <span>Sheets</span>
</p>
```

Secara sederhana:

```mermaid
flowchart TD
    P["p element"] --> T["Text node"]
    P --> S1["span: Cascading"]
    P --> S2["span: Style"]
    P --> S3["span: Sheets"]
```

CSS:

```css
span {
  border: 1px solid black;
}
```

diterapkan pada node `span` yang cocok.

> [!important]
> CSS menentukan presentation dari node DOM tanpa perlu mengubah struktur DOM itu sendiri.

---

## 10. CSS Cascade

Jika beberapa rule berlaku pada element yang sama, browser harus menentukan rule mana yang dipakai.

Proses ini disebut **cascade**.

Materi membagi pertimbangannya menjadi:
1. position/order of appearance,
2. specificity,
3. origin,
4. importance.

Contoh:

```css
p {
  color: red;
}

.note {
  color: green;
}
```

```html
<p class="note">
  Hello
</p>
```

Rule `.note` lebih spesifik dibanding selector `p`.

---

## 11. CSS Selector

### Element Selector

```css
p {
  color: red;
}
```

### Class Selector

```css
.warning {
  color: orange;
}
```

### ID Selector

```css
#main-title {
  color: blue;
}
```

Perbandingan:

| ID | Class |
|---|---|
| Identifier unik | Dapat digunakan berulang |
| Selector `#id` | Selector `.class` |
| ID unik dalam document | Banyak element dapat memakai class yang sama |
| Satu nilai ID per element | Element dapat memiliki beberapa class |

Materi menyarankan class sebagai pilihan utama untuk styling.

---

## 12. Specificity

Specificity menentukan selector mana yang memiliki match lebih kuat.

Model sederhana pada materi:

| Selector | Bobot |
|---|---:|
| Element / pseudo-element | 1 |
| Class / attribute / pseudo-class | 10 |
| ID | 100 |
| Inline style | 1000 |

Contoh:

```css
p {
  color: red;
}

.note {
  color: green;
}

#special {
  color: blue;
}
```

Jika satu element cocok dengan ketiganya, ID memiliki specificity paling tinggi dari ketiga selector tersebut.

---

## 13. `!important`

Contoh:

```css
p {
  color: red !important;
}
```

Materi menjelaskan `!important` memberi declaration tingkat importance yang lebih tinggi dalam cascade.

Jika terlalu sering digunakan, stylesheet menjadi lebih sulit dikendalikan.

---

# BAGIAN C — CSS COMBINATOR

## 14. Descendant Selector

```css
.container div {
  ...
}
```

Memilih semua `div` yang menjadi descendant `.container`, termasuk yang nested lebih dalam.

---

## 15. Child Selector

```css
.container > div {
  ...
}
```

Hanya memilih direct child.

Perbedaan:

```mermaid
flowchart TD
    C[".container"] --> A["div: direct child"]
    A --> B["div: nested descendant"]
    C --> P["p: direct child"]
    A -.->|"Dipilih oleh A > div"| D["Child selector"]
    B -.->|"Dipilih oleh A div"| E["Descendant selector"]
```

---

## 16. Adjacent Sibling Selector

```css
#c1 + div {
  ...
}
```

Memilih sibling yang tepat berada setelah `#c1`.

---

## 17. General Sibling Selector

```css
#c1 ~ div {
  ...
}
```

Memilih sibling `div` yang berada setelah `#c1`.

Ringkasan:

| Syntax | Hubungan |
|---|---|
| `A B` | Descendant |
| `A > B` | Direct child |
| `A + B` | Adjacent sibling |
| `A ~ B` | General sibling |

---

# BAGIAN D — CSS LAYOUT

## 18. Layout Techniques

Materi memperkenalkan:
- normal flow,
- display property,
- Flexbox,
- Grid,
- floats,
- positioning,
- table layout,
- multi-column layout.

Layout menentukan bagaimana element ditempatkan dan berhubungan secara visual.

---

## 19. `display`

Property `display` menentukan bagaimana element dan children-nya diperlakukan.

Nilai yang dibahas antara lain:
- `block`,
- `flex`,
- `grid`,
- `none`.

---

## 20. CSS Box Model

Setiap block box dapat dibayangkan memiliki:

```mermaid
flowchart TD
    M["Margin: ruang di luar border"] --> B["Border: batas elemen"]
    B --> P["Padding: ruang dalam border"]
    P --> C["Content: isi elemen"]
```

- **Content**: area isi.
- **Padding**: ruang di sekitar content.
- **Border**: batas.
- **Margin**: ruang di luar border.

Box model penting karena ukuran visual element tidak hanya ditentukan content.

---

## 21. CSS Grid

```css
.container {
  display: grid;
}
```

Grid merupakan layout **dua dimensi**, sehingga dapat mengatur row dan column.

Materi juga membahas:

```css
grid-auto-flow: row;
```

dan:

```css
grid-auto-flow: column;
```

untuk menentukan arah penempatan otomatis child.

---

## 22. Flexbox

```css
section {
  display: flex;
}
```

Flexbox merupakan layout **satu dimensi**.

Konsep penting:
- flex container,
- flex item,
- main axis,
- cross axis.

Flexbox berguna untuk alignment, pembagian space, dan layout baris/kolom yang fleksibel.

---

## 23. Grid vs Flexbox

| Flexbox | Grid |
|---|---|
| Fokus satu dimensi | Fokus dua dimensi |
| Row atau column | Row dan column |
| Cocok untuk alignment komponen | Cocok untuk layout area lebih kompleks |

---

## 24. `display: none` vs `visibility: hidden`

### `display: none`

Element tidak tampil dan tidak mengambil space.

### `visibility: hidden`

Element tidak terlihat tetapi space layout masih dipertahankan.

Ini merupakan perbedaan penting dalam layout.

---

## 25. Overflow

`overflow` mengatur content yang melebihi ukuran parent.

| Nilai | Perilaku |
|---|---|
| `visible` | Tetap terlihat |
| `hidden` | Dipotong |
| `scroll` | Scrollbar disediakan |
| `auto` | Scrollbar muncul jika diperlukan |

---

# BAGIAN E — HTML5

## 26. Fitur HTML5

Materi memperkenalkan:
- semantic elements,
- Web Forms 2.0,
- Persistent Local Storage,
- WebSocket,
- Server-Sent Events,
- Canvas,
- Audio & Video,
- Geolocation,
- Microdata,
- Drag and Drop.

HTML5 memperluas web dari document platform menjadi platform aplikasi yang lebih kaya.

---

## 27. Semantic Elements

Beberapa element:

### `<section>`
Bagian dokumen/aplikasi.

### `<article>`
Konten yang dapat berdiri sendiri.

### `<aside>`
Konten pendukung.

### `<header>`
Header section/page.

### `<footer>`
Footer section/page.

### `<nav>`
Bagian navigasi.

### `<figure>`
Mengelompokkan embedded content seperti image/video.

Contoh:

```html
<body>
  <header>...</header>
  <nav>...</nav>

  <article>
    <section>...</section>
  </article>

  <aside>...</aside>
  <footer>...</footer>
</body>
```

---

## 28. HTML5 Forms

Materi membahas input type seperti:
- `datetime-local`,
- `date`,
- `month`,
- `week`,
- `time`,
- `number`,
- `range`,
- `email`,
- `url`.

Contoh:

```html
<input type="email">
<input type="date">
<input type="range">
```

Type yang lebih spesifik memberi semantic input yang lebih jelas.

---

# BAGIAN F — WEB STORAGE

## 29. Web Storage

HTML5 memperkenalkan:
- `sessionStorage`,
- `localStorage`.

Keduanya menyimpan informasi secara lokal pada browser.

---

## 30. Local Storage

```javascript
localStorage.setItem(
  "theme",
  "dark"
);

const theme =
  localStorage.getItem(
    "theme"
  );
```

Materi menggambarkan local storage untuk penyimpanan yang bertahan lebih lama.

---

## 31. Session Storage

Session storage digunakan untuk data yang terkait dengan page session.

| Session Storage | Local Storage |
|---|---|
| Berorientasi session/tab | Lebih persistent |
| Cocok untuk state sementara | Cocok untuk data lokal lebih lama |

---

# BAGIAN G — WEBSOCKET

## 32. WebSocket

WebSocket adalah komunikasi bidirectional antara browser dan server.

```mermaid
sequenceDiagram
    participant B as Browser
    participant S as Server
    B->>S: WebSocket handshake
    S-->>B: Koneksi terbuka
    B->>S: Message dari browser
    S-->>B: Message dari server
    S-->>B: Update lain, tanpa request baru
```

Browser dapat mengirim:

```javascript
socket.send(data);
```

dan menerima message melalui:

```javascript
socket.onmessage = ...
```

---

## 33. WebSocket Events

| Event | Handler | Makna |
|---|---|---|
| open | `onopen` | Connection terbuka |
| message | `onmessage` | Message diterima |
| error | `onerror` | Error |
| close | `onclose` | Connection ditutup |

---

# BAGIAN H — WEB WORKER DAN SERVICE WORKER

## 34. Web Worker

Web Worker adalah JavaScript yang berjalan di background tanpa mengganggu main page script.

```mermaid
flowchart LR
    UI["Main UI Thread"] -->|"Kirim pesan"| W["Web Worker"]
    W -->|"Hasil via message"| UI
    UI --> DOM["Manipulasi DOM"]
```

Materi menekankan worker digunakan agar proses tertentu dapat berlangsung di background.

---

## 35. Service Worker

Service Worker adalah script background yang dapat berada di antara browser dan network.

Pemanfaatan yang dibahas:
- fetch content/file,
- cache,
- offline support,
- kemampuan Progressive Web App.

```mermaid
flowchart TD
    P["Web Page"] --> SW["Service Worker"]
    SW -->|"Cache hit"| C[("Cache")]
    SW -->|"Perlu jaringan"| N["Network"]
    C --> R["Response ke halaman"]
    N --> R
```

---

# 36. Hubungan Seluruh Materi

```mermaid
flowchart TD
    HTML["HTML: struktur"] --> DOM["DOM Tree"]
    CSS["CSS: aturan tampilan"] --> ST["Style"]
    DOM --> L["Layout"]
    ST --> L
    L --> R["Render halaman"]
    JS["JavaScript: interaksi"] -->|"Baca / ubah"| DOM
```

---

# 37. Yang Perlu Diingat untuk UTS

> [!important]
> 1. HTML vs CSS.
> 2. Element, tag, attribute.
> 3. Block vs inline.
> 4. `div` vs `span`.
> 5. Form element.
> 6. DOM dan CSS.
> 7. Cascade.
> 8. ID vs class.
> 9. Specificity.
> 10. `!important`.
> 11. CSS combinator.
> 12. Box model.
> 13. Flexbox vs Grid.
> 14. `display: none` vs `visibility: hidden`.
> 15. Overflow.
> 16. Semantic HTML5.
> 17. HTML5 form.
> 18. Session Storage vs Local Storage.
> 19. WebSocket.
> 20. Web Worker vs Service Worker.

## Mini Latihan

1. Apa perbedaan element, tag, dan attribute?
2. Apa perbedaan descendant selector dan child selector?
3. Bagaimana specificity menentukan style yang menang?
4. Mengapa Flexbox disebut one-dimensional dan Grid two-dimensional?
5. Apa perbedaan WebSocket dan Web Worker?
