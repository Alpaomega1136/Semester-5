
# IF3110 — AJAX

> [!abstract] Gambaran Materi
> AJAX memungkinkan JavaScript pada halaman web berkomunikasi dengan server dan memperbarui sebagian halaman **tanpa melakukan full page reload**. Materi membahas konsep AJAX, `XMLHttpRequest`, `readyState`, GET/POST, asynchronous request, same-origin policy, CORS, Fetch API, dan pola penggunaan AJAX.

---

# BAGIAN A — KONSEP AJAX

## 1. Apa itu AJAX?

**AJAX = Asynchronous JavaScript And XML**

Materi menekankan bahwa AJAX **bukan bahasa pemrograman**.

AJAX adalah kombinasi teknologi:
- JavaScript,
- `XMLHttpRequest`,
- HTML DOM.

JavaScript mengirim request ke server, menerima response, lalu dapat memperbarui DOM.

---

## 2. Mengapa AJAX Dibutuhkan?

Tanpa AJAX, pola tradisional sering berupa:

```mermaid
sequenceDiagram
    participant U as User
    participant B as Browser
    participant S as Server
    U->>B: Klik link / submit form
    B->>S: HTTP Request
    S-->>B: Halaman HTML baru
    B-->>U: Full page reload
```

Dengan AJAX:

```mermaid
sequenceDiagram
    participant U as User
    participant JS as JavaScript / DOM
    participant S as Server
    U->>JS: Klik / input
    JS->>S: HTTP via Fetch / XHR
    S-->>JS: JSON / data response
    JS->>JS: Ubah sebagian DOM
    JS-->>U: Tampilan diperbarui, tanpa reload penuh
```

Hanya bagian yang diperlukan pada page yang diubah.

---

## 3. Apa yang Dapat Dilakukan AJAX?

Materi menggambarkan AJAX dapat:
- membaca data dari web server setelah halaman selesai dimuat,
- memperbarui halaman tanpa reload keseluruhan,
- mengirim data ke server di background.

Contoh:
- autocomplete,
- form submission,
- dynamic content,
- rating/voting,
- periodic update.

---

# BAGIAN B — AJAX INTERACTION

## 4. Alur Interaksi AJAX

Secara konseptual:

```mermaid
flowchart LR
    A["User Event"] --> J["JavaScript"]
    J --> X["XMLHttpRequest / Fetch"]
    X --> H["HTTP Request"]
    H --> S["Server + Logic"]
    S --> R["HTTP Response"]
    R --> J
    J --> D["Partial DOM Update"]
```

AJAX tidak mengganti HTTP. AJAX memakai HTTP dari JavaScript.

---

## 5. Contoh AJAX Dasar

HTML:

```html
<div id="demo">
  <h2>
    Let AJAX change this text
  </h2>

  <button
    type="button"
    onclick="loadDoc()"
  >
    Change Content
  </button>
</div>
```

JavaScript:

```javascript
function loadDoc() {
  var xhttp =
    new XMLHttpRequest();

  xhttp.onreadystatechange =
    function () {
      if (
        this.readyState == 4 &&
        this.status == 200
      ) {
        document
          .getElementById("demo")
          .innerHTML =
            this.responseText;
      }
    };

  xhttp.open(
    "GET",
    "ajax_info.txt",
    true
  );

  xhttp.send();
}
```

Urutan proses:
1. membuat object request,
2. mendefinisikan handler,
3. membuka request,
4. mengirim request,
5. menunggu response,
6. mengubah DOM.

---

# BAGIAN C — XMLHTTPREQUEST

## 6. Apa itu `XMLHttpRequest`?

`XMLHttpRequest` adalah object yang disediakan browser untuk bertukar data dengan server.

Walaupun namanya mengandung XML, response tidak harus XML.

Materi juga menyebut browser modern dapat menggunakan **Fetch API** sebagai alternatif yang lebih sederhana.

---

## 7. Membuat XMLHttpRequest

```javascript
var xhttp =
  new XMLHttpRequest();
```

Object ini kemudian dikonfigurasi dengan `open()` dan dikirim dengan `send()`.

---

## 8. `open()`

Bentuk yang dibahas:

```javascript
xhttp.open(
  method,
  url,
  async,
  user,
  password
);
```

Parameter penting:
- `method` → GET/POST,
- `url` → target,
- `async` → asynchronous atau synchronous.

Contoh:

```javascript
xhttp.open(
  "GET",
  "/data",
  true
);
```

---

## 9. `send()`

Untuk GET:

```javascript
xhttp.send();
```

Untuk request dengan body:

```javascript
xhttp.send(
  "name=Raymond"
);
```

`send()` benar-benar memulai request yang sebelumnya telah dikonfigurasi oleh `open()`.

---

## 10. Method XMLHttpRequest Lain

Materi membahas:
- `abort()`
- `getAllResponseHeaders()`
- `getResponseHeader()`
- `setRequestHeader()`

Contoh:

```javascript
xhttp.setRequestHeader(
  "Content-type",
  "application/x-www-form-urlencoded"
);
```

Header menentukan metadata request.

---

# BAGIAN D — READYSTATE DAN STATUS

## 11. `readyState`

`readyState` menunjukkan status proses XMLHttpRequest.

| Value | Arti |
|---:|---|
| 0 | Request belum diinisialisasi |
| 1 | Connection/request telah dibuka |
| 2 | Request diterima / response header tersedia |
| 3 | Response sedang diproses |
| 4 | Request selesai |

Materi paling sering memeriksa:

```javascript
this.readyState == 4
```

yang berarti request sudah selesai.

---

## 12. HTTP `status`

`status` berbeda dengan `readyState`.

Contoh:

```javascript
this.status == 200
```

berarti server memberi HTTP `200`.

Jadi:

```javascript
if (
  this.readyState == 4 &&
  this.status == 200
) {
  ...
}
```

berarti:
- operasi XMLHttpRequest selesai,
- HTTP response menunjukkan keberhasilan yang diharapkan.

> [!important]
> `readyState` adalah status proses XMLHttpRequest, sedangkan `status` adalah HTTP status code.

---

## 13. `onreadystatechange`

Property:

```javascript
xhttp.onreadystatechange =
  function () {
    ...
  };
```

menentukan function yang dijalankan ketika `readyState` berubah.

Karena state dapat berubah beberapa kali, handler biasanya memeriksa apakah state telah mencapai kondisi yang diinginkan.

---

# BAGIAN E — GET DAN POST

## 14. Mengirim Data dengan GET

Contoh:

```javascript
xhttp.open(
  "GET",
  "demo?fname=Henry&lname=Ford",
  true
);

xhttp.send();
```

Parameter berada di URL query string.

GET sesuai untuk operasi retrieval sesuai semantik HTTP.

---

## 15. Mengirim Data dengan POST

Contoh:

```javascript
xhttp.open(
  "POST",
  "/submit",
  true
);

xhttp.setRequestHeader(
  "Content-type",
  "application/x-www-form-urlencoded"
);

xhttp.send(
  "fname=Henry&lname=Ford"
);
```

Payload berada pada body.

Materi menyebut POST cocok untuk data yang perlu dikirim dalam request body.

---

## 16. AJAX Tidak Mengubah Semantik HTTP

AJAX hanya mengubah **cara client membuat request**.

```text
AJAX GET  -> tetap HTTP GET
AJAX POST -> tetap HTTP POST
```

Jadi konsep method, header, body, status code, dan server-side processing tetap mengikuti HTTP.

---

# BAGIAN F — ASYNCHRONOUS VS SYNCHRONOUS

## 17. Asynchronous Request

```javascript
xhttp.open(
  "GET",
  "/data",
  true
);
```

`true` berarti asynchronous.

JavaScript tidak harus berhenti menunggu response.

Ketika response tersedia, handler/event digunakan untuk memprosesnya.

---

## 18. Mengapa Asynchronous Penting?

Browser harus tetap mampu:
- menerima input user,
- melakukan rendering,
- menjalankan event handler lain.

Jika request memblokir execution:

```text
JavaScript waiting
      ↓
UI ikut tertahan
```

Asynchronous request memungkinkan aplikasi tetap responsif.

---

## 19. Synchronous Request

Materi juga menunjukkan:

```javascript
xhttp.open(
  "GET",
  "/data",
  false
);
```

`false` berarti synchronous.

Materi menyebut bentuk ini dapat digunakan untuk testing tertentu tetapi tidak direkomendasikan karena JavaScript berhenti sampai response diterima.

---

# BAGIAN G — RESPONSE

## 20. `responseText`

Jika response diperlakukan sebagai text:

```javascript
var text =
  xhttp.responseText;
```

Nilai tersebut dapat langsung digunakan untuk mengubah DOM.

Contoh:

```javascript
document
  .getElementById("demo")
  .innerHTML =
    xhttp.responseText;
```

---

## 21. `responseXML`

`XMLHttpRequest` memiliki parser XML.

Jika response berupa XML:

```javascript
var xml =
  xhttp.responseXML;
```

Hasilnya dapat diproses melalui XML DOM.

Materi menunjukkan contoh membaca node XML dan membentuk output HTML dari data tersebut.

---

## 22. Response Header

Semua header:

```javascript
xhttp
  .getAllResponseHeaders();
```

Header tertentu:

```javascript
xhttp
  .getResponseHeader(
    "Content-Type"
  );
```

AJAX tetap mempunyai akses ke metadata HTTP response melalui API browser sesuai aturan platform.

---

# BAGIAN H — SAME-ORIGIN POLICY

## 23. Apa itu Same-Origin Policy?

Browser membatasi script agar tidak bebas mengakses resource dari origin berbeda.

Origin berkaitan dengan:
- scheme,
- host,
- port.

Contoh:

```text
https://example.com:443
```

Resource cross-origin tidak selalu dapat dibaca oleh script secara bebas.

---

## 24. Mengapa Same-Origin Policy Ada?

Tujuannya membatasi script dari suatu origin mengakses data sensitif dari origin lain tanpa izin.

Secara konsep:

```text
Site A JavaScript
      |
      X
      |
Private data Site B
```

Browser menerapkan boundary keamanan antar-origin.

---

# BAGIAN I — CORS

## 25. CORS

**CORS (Cross-Origin Resource Sharing)** memungkinkan server memberi izin cross-origin tertentu.

Server dapat memberi response header yang mengizinkan origin tertentu.

Konsep:

```mermaid
flowchart TD
    A["Cross-origin request"] --> B["Server memberi CORS headers"]
    B --> C{"Browser mengizinkan pembacaan?"}
    C -->|"Ya"| D["JavaScript menerima response"]
    C -->|"Tidak"| E["Response diblokir untuk script"]
```

Materi menyebut CORS sebagai exception mechanism terhadap restriction same-origin.

---

# BAGIAN J — FETCH API

## 26. Apa itu Fetch API?

Fetch API menyediakan interface modern untuk mengambil resource melalui network.

Contoh:

```javascript
fetch("/api/data")
  .then(
    response =>
      response.json()
  )
  .then(
    data =>
      console.log(data)
  );
```

`fetch()` mengembalikan Promise.

---

## 27. Fetch dengan Async/Await

```javascript
async function loadData() {
  const response =
    await fetch(
      "/api/data"
    );

  const data =
    await response.json();

  console.log(data);
}
```

Fetch terhubung langsung dengan konsep Promise dan async/await pada materi JavaScript.

---

## 28. XMLHttpRequest vs Fetch

| XMLHttpRequest | Fetch |
|---|---|
| API yang lebih lama | API yang lebih modern |
| Banyak memakai event/property | Promise-based |
| Memiliki `readyState` | Menggunakan Promise workflow |
| Masih didukung | Umum untuk code baru |

Keduanya termasuk Web Platform API untuk melakukan network request.

---

# BAGIAN K — AJAX USE CASE

## 29. Form Submission dan Dynamic Content

AJAX dapat mengirim form tanpa reload seluruh halaman.

```mermaid
flowchart TD
    A["Submit form"] --> B["JavaScript membuat request AJAX"]
    B --> C["Server validates input"]
    C --> D["Response: success / error"]
    D --> E["Update message pada DOM"]
```

---

## 30. Autocomplete

Contoh:

```text
User mengetik "Ban"
      ↓
Request ke server
      ↓
Server mencari kandidat
      ↓
Bandung
Bangkok
Bandar Lampung
```

Suggestion dapat ditampilkan tanpa berpindah halaman.

---

## 31. Voting / Rating

User dapat memberi rating:

```text
Klik ★★★★★
     ↓
AJAX POST
     ↓
Server simpan
     ↓
Update rating UI
```

Page tidak perlu reload penuh.

---

# BAGIAN L — AJAX PATTERN

## 32. Periodic Refresh / Polling

Client mengecek server secara periodik.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    loop Setiap interval polling
      C->>S: GET /updates
      S-->>C: Data terbaru / tidak ada perubahan
    end
```

Polling sederhana, tetapi tetap menghasilkan request meskipun tidak ada data baru.

---

## 33. Predictive Fetch

Materi membahas pola di mana aplikasi mencoba menebak apa yang kemungkinan dilakukan user berikutnya lalu mengambil data terlebih dahulu.

```text
Current action
    ↓
Predict next action
    ↓
Fetch data earlier
```

Tujuannya meningkatkan responsiveness.

---

## 34. Multi-Stage Download

Large data/resource dapat diambil dalam beberapa tahap.

```mermaid
flowchart TD
    A["Load halaman inti"] --> B["Tampilkan UI lebih awal"]
    B --> C["Fetch konten tambahan"]
    C --> D["Tambahkan konten ke DOM"]
```

Aplikasi tidak harus menunggu seluruh data sebelum mulai menampilkan bagian yang sudah tersedia.

---

# 35. Hubungan Seluruh Materi

```mermaid
flowchart TD
    E["Event pengguna"] --> J["JavaScript"]
    J --> X["XHR atau Fetch"]
    X --> H["HTTP"]
    H --> S["Server"]
    S --> R["Response"]
    R --> J
    J --> DOM["DOM updated"]
```

---

# 36. Yang Perlu Diingat untuk UTS

> [!important]
> 1. AJAX bukan programming language.
> 2. AJAX = JavaScript + browser network API + DOM.
> 3. Tujuan partial update tanpa full reload.
> 4. `XMLHttpRequest`.
> 5. `open()` dan `send()`.
> 6. `readyState`.
> 7. HTTP `status`.
> 8. `onreadystatechange`.
> 9. GET vs POST pada AJAX.
> 10. Asynchronous vs synchronous.
> 11. `responseText`.
> 12. `responseXML`.
> 13. Response header.
> 14. Same-origin policy.
> 15. CORS.
> 16. Fetch API.
> 17. XMLHttpRequest vs Fetch.
> 18. Polling.
> 19. Predictive Fetch.
> 20. Multi-stage download.

## Mini Latihan

1. Mengapa AJAX dapat memperbarui halaman tanpa full reload?
2. Apa perbedaan `readyState` dan HTTP `status`?
3. Mengapa asynchronous request lebih cocok untuk browser UI?
4. Apa fungsi same-origin policy?
5. Apa hubungan CORS dengan same-origin policy?
6. Apa perbedaan utama XMLHttpRequest dan Fetch?
