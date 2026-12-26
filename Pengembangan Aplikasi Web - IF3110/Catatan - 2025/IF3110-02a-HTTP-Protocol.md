# IF3110 — HTTP Protocol

> [!abstract] Gambaran Materi
> HTTP adalah protocol utama komunikasi Web. Materi ini membahas model request-response, struktur request/response, methods, status code, headers, form processing, authentication, session, caching, persistent connection, HTTP/1.0–1.1, HTTP/2, dan HTTPS.

---

# BAGIAN A — DASAR HTTP

## 1. Apa itu HTTP?

HTTP merupakan protocol dasar World Wide Web.

Karakteristik utama pada materi:
- sederhana,
- memakai paradigma request-response,
- tidak mengelola state secara langsung,
- berada pada application layer,
- pada materi ini dijelaskan berjalan di atas TCP.

Model sederhananya:

```mermaid
sequenceDiagram
    participant B as Browser / Client
    participant S as Web Server
    B->>S: HTTP Request
    S-->>B: HTTP Response
```

Kesederhanaan HTTP menjadi kekuatan, tetapi juga berarti kebutuhan seperti session harus dibangun menggunakan mekanisme tambahan.

---

## 2. Request-Response Paradigm

Dalam transaksi HTTP dasar:

```text
Request
   ↓
Response
```

Client memulai komunikasi dengan request, lalu server menjawab dengan response.

HTTP request dan response memiliki struktur yang mirip:
- start line,
- headers,
- baris kosong,
- optional message body.

---

## 3. Stateless Protocol

HTTP bersifat **stateless** pada level protocol.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: Request A
    S-->>C: Response A
    C->>S: Request B (context sendiri)
    S-->>C: Response B
    Note over C,S: HTTP sendiri tidak menyimpan context percakapan
```

Request B tidak otomatis membawa knowledge mengenai Request A.

Jika aplikasi perlu continuity, aplikasi dapat menggunakan:
- cookie,
- session,
- token,
- database state.

> [!important]
> Stateless HTTP bukan berarti web application tidak dapat mempertahankan state.

---

# BAGIAN B — STRUKTUR HTTP MESSAGE

## 4. Struktur Umum Request

```http
METHOD /path HTTP/version
Header-Name: value
Header-Name: value

[optional request body]
```

Contoh:

```http
GET /products?id=10 HTTP/1.1
Host: example.com
User-Agent: Browser
```

Bagian pertama disebut **request line**.

---

## 5. Struktur Umum Response

```http
HTTP/version status-code message
Header-Name: value
Header-Name: value

[optional response body]
```

Contoh:

```http
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: 16

{"status":"ok"}
```

Bagian pertama disebut **status line**.

---

## 6. Anatomy HTTP/1.0

Materi memberi contoh:

```http
GET / HTTP/1.0
Host: www.yahoo.com
```

Response:

```http
HTTP/1.0 200 OK
Date: Tue, 16 Feb 2010 19:21:24 GMT
Content-Type: text/html

<html>
  <head>
    <title>Yahoo!</title>
  </head>
</html>
```

Elemen penting:
- request/status line,
- headers,
- empty line sebagai delimiter,
- body.

---

## 7. Browser Mengambil Resource Tambahan

Browser tidak berhenti setelah menerima satu HTML document.

Jika HTML mengandung:

```html
<img src="photo.jpg">
```

maka alurnya:

```mermaid
sequenceDiagram
    participant B as Browser
    participant S as Server
    B->>S: GET /index.html
    S-->>B: 200 OK + HTML
    Note over B: Parsing HTML menemukan photo.jpg
    B->>S: GET /photo.jpg
    S-->>B: 200 OK + image
```

Satu halaman dapat memicu banyak HTTP request.

---

# BAGIAN C — HTTP REQUEST METHODS

## 8. Method yang Dibahas

Materi mencantumkan:

- GET
- POST
- HEAD
- PUT
- DELETE
- TRACE
- OPTIONS
- CONNECT
- PATCH

Setiap method mempunyai semantik berbeda.

---

## 9. GET

GET digunakan untuk mengambil resource/data.

```http
GET /products/10 HTTP/1.1
Host: example.com
```

Parameter dapat berada pada query string:

```text
/search?q=http&page=2
```

Dalam materi, GET digunakan untuk retrieval tanpa modification/deletion terhadap resource.

---

## 10. POST

POST digunakan untuk mengirim data agar diproses server/resource.

```http
POST /login HTTP/1.1
Host: example.com
Content-Type:
application/x-www-form-urlencoded

username=raymond&password=secret
```

Data utama berada pada request body.

POST umum digunakan untuk:
- form submission,
- data processing,
- operasi yang membutuhkan request body.

---

# BAGIAN D — FORM PROCESSING

## 11. `application/x-www-form-urlencoded`

Form POST dapat menggunakan:

```http
Content-Type:
application/x-www-form-urlencoded
```

Body:

```text
username=raymond&age=20
```

Data dikirim sebagai pasangan nama-value.

---

## 12. `multipart/form-data`

File upload menggunakan:

```http
Content-Type:
multipart/form-data
```

Secara konsep:

```text
Request Body
├── field username
├── field description
└── file upload
```

Format multipart memungkinkan satu request membawa beberapa bagian data berbeda.

---

## 13. GET vs POST

Materi membandingkan GET dan POST sebagai berikut.

### GET
- parameter terlihat di URL,
- URL dapat muncul pada browser history,
- URL dapat dibookmark,
- digunakan untuk retrieve data,
- berkaitan dengan caching.

### POST
- data utama tidak tampil di URL,
- body digunakan untuk mengirim payload,
- cocok untuk form submission/pemrosesan.

Ringkasan:

| GET | POST |
|---|---|
| Data biasanya pada query string | Data biasanya pada body |
| Retrieval | Submit/process |
| Cocok untuk query yang dapat dibookmark | Cocok untuk action/form |
| URL merepresentasikan parameter | Payload berada di body |

> [!note]
> Untuk UTS, gunakan framing yang diberikan materi: GET untuk retrieval, POST untuk submission/processing.

---

# BAGIAN E — METHOD LAIN

## 14. HEAD

HEAD mirip GET, tetapi response tidak memiliki message body.

```http
HEAD /logo.png HTTP/1.1
Host: example.com
```

Server mengembalikan header seperti:
- `Content-Type`,
- `Content-Length`,
- `Last-Modified`.

HEAD berguna ketika client hanya memerlukan metadata.

---

## 15. PUT

PUT digunakan untuk menyimpan resource pada URI tertentu.

```http
PUT /profiles/10 HTTP/1.1
Content-Type: application/json

{
  "name": "Raymond"
}
```

Pada materi, jika URI menunjuk resource yang ada, resource tersebut diperbarui.

---

## 16. DELETE

DELETE meminta penghapusan resource.

```http
DELETE /products/10 HTTP/1.1
```

Server tetap menentukan apakah action tersebut diizinkan.

---

## 17. TRACE

TRACE meminta server mengirim kembali request yang diterimanya.

Tujuannya dalam materi adalah membantu client melihat apakah ada informasi tambahan/perubahan dari HTTP proxy.

```mermaid
sequenceDiagram
    participant C as Client
    participant P as Proxy
    participant S as Server
    C->>P: TRACE /path
    P->>S: Forward request
    S-->>P: Echo request (jika TRACE aktif)
    P-->>C: HTTP response
```

---

## 18. OPTIONS

OPTIONS digunakan untuk mengetahui method/capability yang didukung server pada URL tertentu.

```http
OPTIONS /products HTTP/1.1
```

Server dapat memberi informasi method yang diizinkan.

---

## 19. CONNECT

CONNECT digunakan untuk membentuk tunnel melalui intermediary/proxy.

```text
Client
  |
CONNECT target:443
  v
Proxy
  |
tunnel
  v
Target Server
```

Materi menghubungkannya dengan koneksi HTTPS melalui proxy.

---

## 20. PATCH

PATCH digunakan untuk modification sebagian resource.

```http
PATCH /users/10 HTTP/1.1
Content-Type: application/json

{
  "displayName": "Ray"
}
```

Berbeda dari mengganti seluruh representation, PATCH berfokus pada partial modification.

---

# BAGIAN F — STATUS CODE

## 21. Kategori Status Code

Status code memberi tahu client apakah response sesuai harapan.

| Kelas | Makna |
|---|---|
| 1xx | Information |
| 2xx | Success |
| 3xx | Redirection |
| 4xx | Client request error |
| 5xx | Server error |

Digit pertama menunjukkan kategori umum.

---

## 22. Contoh Status

### 2xx

```http
200 OK
```

Request berhasil.

### 3xx

Digunakan untuk redirection atau response condition tertentu.

### 4xx

Menunjukkan masalah pada request/client context.

Contoh:

```http
404 Not Found
```

### 5xx

Menunjukkan kegagalan pada server.

Contoh:

```http
500 Internal Server Error
```

---

# BAGIAN G — HTTP HEADERS

## 23. Header sebagai Metadata

Header berbentuk pasangan:

```text
Name: Value
```

Contoh:

```http
Content-Type: text/html
```

Header dapat menjelaskan:
- request,
- response,
- body,
- connection,
- authentication,
- caching,
- cookie.

---

## 24. General Header

Contoh:

```http
Date:
Sun, 11 Feb 2001 22:28:31 GMT
```

memberikan informasi waktu message.

Contoh lain:

```http
Connection: close
```

berhubungan dengan connection management pada HTTP/1.x yang dibahas materi.

---

## 25. Request Header

### `User-Agent`

```http
User-Agent:
Mozilla/...
```

Memberi informasi client/browser.

### `Host`

```http
Host:
www.example.com
```

Menentukan hostname target.

### `Referer`

```http
Referer:
http://example.com/page
```

Menunjukkan referring URL dalam context yang sesuai.

---

## 26. Response Header

### `Location`

```http
Location:
https://example.com/new-page
```

Digunakan untuk menunjukkan lokasi target, misalnya pada redirect.

### `Server`

```http
Server:
Apache/...
```

Dapat menunjukkan software server.

---

## 27. Entity/Representation Header

### `Content-Type`

```http
Content-Type:
text/html
```

Menjelaskan jenis body.

### `Content-Length`

```http
Content-Length: 1234
```

Menjelaskan panjang message body.

### `Last-Modified`

```http
Last-Modified:
Sun, 11 Feb 2001 22:28:31 GMT
```

Menunjukkan waktu terakhir content dimodifikasi dan dapat digunakan dalam mekanisme caching.

---

# BAGIAN H — VIRTUAL HOSTING

## 28. Virtual Hosting

Satu server dapat melayani beberapa hostname.

```http
GET / HTTP/1.1
Host: finance.example.com
```

atau:

```http
GET / HTTP/1.1
Host: shop.example.com
```

Server menggunakan `Host` untuk menentukan virtual host yang dimaksud.

```mermaid
flowchart TD
    B1["Browser: finance.example.com"] --> IP["Satu server / IP"]
    B2["Browser: shop.example.com"] --> IP
    IP --> H{"Header Host"}
    H -->|"finance.example.com"| F["Website Finance"]
    H -->|"shop.example.com"| S["Website Shop"]
```

---

# BAGIAN I — AUTHENTICATION

## 29. HTTP Authentication

Materi menunjukkan pola challenge-response.

Server dapat mengirim:

```http
HTTP/1.1 401 ...
WWW-Authenticate:
Basic realm="Chapter3"
```

Client kemudian mengirim:

```http
Authorization:
Basic <credential>
```

Alurnya:

```mermaid
sequenceDiagram
    participant C as Browser
    participant S as Server
    C->>S: GET /restricted
    S-->>C: 401 + WWW-Authenticate
    C->>S: Request + Authorization
    S->>S: Verifikasi kredensial
    S-->>C: Response berhasil atau ditolak
```

---

# BAGIAN J — SESSION MANAGEMENT

## 30. Cookie untuk Session

HTTP stateless, tetapi aplikasi perlu mengingat user/context.

Response:

```http
Set-Cookie:
CLIENT=Rich; path=/movies
```

Request berikutnya:

```http
Cookie:
CLIENT=Rich
```

Dengan cara ini, request dapat dikaitkan dengan state tertentu.

---

## 31. Mengapa HTTP Tetap Stateless?

Walaupun aplikasi menggunakan cookie/session, HTTP request tetap message yang diproses secara terpisah.

```mermaid
sequenceDiagram
    participant C as Browser
    participant S as Web Application
    participant D as Session Store
    C->>S: Login
    S->>D: Buat session ID abc
    S-->>C: Set-Cookie: session=abc
    C->>S: GET /profile + Cookie: session=abc
    S->>D: Lookup abc
    D-->>S: User context
    S-->>C: Profile response
```

Session management dibangun **di atas HTTP**, bukan mengubah sifat dasar HTTP menjadi stateful.

---

# BAGIAN K — CACHING CONTROL

## 32. `If-Modified-Since`

Materi menunjukkan conditional request:

```http
GET /resource HTTP/1.1
Host: example.com
If-Modified-Since:
Fri, 11 Feb 2001 22:28:00 GMT
```

Client memberi tahu server waktu versi yang sudah dimiliki.

Jika content belum berubah, server tidak perlu selalu mengirim seluruh representation lagi.

Tujuan caching:
- mengurangi data transfer,
- mempercepat loading,
- mengurangi beban server.

---

# BAGIAN L — PERSISTENT CONNECTION

## 33. HTTP/1.0

Materi menggambarkan HTTP/1.0 memakai TCP connection terpisah untuk setiap request.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    Note over C,S: HTTP/1.0: koneksi terpisah (model slide)
    C->>S: Buka TCP #1, Request 1
    S-->>C: Response 1, tutup #1
    C->>S: Buka TCP #2, Request 2
    S-->>C: Response 2, tutup #2
```

Kerugiannya:
- connection setup berulang,
- overhead,
- latency meningkat.

---

## 34. HTTP/1.1 Persistent Connection

HTTP/1.1 memungkinkan satu connection digunakan beberapa request.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    Note over C,S: HTTP/1.1 persistent connection
    C->>S: Buka koneksi TCP
    C->>S: Request 1
    S-->>C: Response 1
    C->>S: Request 2 (koneksi sama)
    S-->>C: Response 2
```

Ini mengurangi kebutuhan membuat koneksi baru setiap request.

Materi menampilkan:

```http
Connection: Close
```

dan:

```http
Connection: Keep-Alive
```

dalam pembahasan connection management.

---

# BAGIAN M — HTTP/1.1 VS HTTP/1.0

## 35. Perubahan yang Dibahas

Materi menyebut HTTP/1.1 memiliki:
- method tambahan,
- header tambahan,
- transfer coding/chunk encoding,
- persistent connection,
- request pipelining.

---

## 36. Chunked Transfer Coding

Konsepnya adalah body dapat dikirim dalam beberapa chunk.

```text
Response
  |
 chunk 1
 chunk 2
 chunk 3
 end
```

Ini memungkinkan transfer berjalan meskipun keseluruhan content belum tersedia sejak awal.

---

## 37. Request Pipelining

Pada pipelining, client dapat mengirim beberapa request tanpa menunggu response pertama selesai sebelum request berikutnya dikirim.

Namun response tetap dapat mengalami blocking karena urutan penyelesaian.

Ini menjadi salah satu masalah yang kemudian ditangani lebih baik oleh HTTP/2.

---

# BAGIAN N — MASALAH HTTP/1.1

## 38. Head-of-Line Blocking

Pada HTTP/1.x yang dibahas materi, request berikutnya dapat terhambat oleh request sebelumnya.

```mermaid
flowchart TD
    A["Request A memerlukan waktu"] --> B["Response A belum selesai"]
    B --> C["Response B menunggu"]
    C --> D["Response C ikut menunggu"]
    D --> E["Head-of-Line Blocking pada HTTP/1.x"]
```

Ini disebut **head-of-line blocking**.

---

## 39. Multiple TCP Connections

Untuk memperoleh paralelisme, browser dapat membuka beberapa TCP connection per origin.

```text
Connection 1 -> CSS
Connection 2 -> JS
Connection 3 -> image
```

Tetapi connection memiliki cost:
- setup,
- state,
- resource client/server.

Ketika batas jumlah connection tercapai, request tambahan harus menunggu.

---

## 40. Optimisasi HTTP/1.1

Materi menyebut beberapa teknik yang pernah digunakan untuk mengurangi biaya request:

### Image Spriting
Menggabungkan banyak image kecil menjadi satu file.

### Resource Inlining
Memasukkan resource langsung ke document.

### File Concatenation
Menggabungkan banyak CSS/JS menjadi satu file.

### Domain Sharding
Membagi resource ke beberapa domain untuk membuka lebih banyak connection paralel.

### CDN
Mendistribusikan resource ke lokasi yang lebih dekat dengan pengguna.

---

# BAGIAN O — HTTP/2

## 41. Tujuan HTTP/2

HTTP/2 membahas sejumlah masalah performance HTTP/1.1.

Fitur pada materi:
- binary protocol,
- multiplexing,
- flow control,
- stream prioritization,
- header compression,
- server push.

---

## 42. Binary Framing

HTTP/2 menggunakan binary framing.

Application semantics tetap HTTP, tetapi cara message ditransmisikan berbeda dari HTTP/1.x yang text-oriented.

---

## 43. Multiplexing

Salah satu perubahan utama:

```mermaid
flowchart LR
    B["Browser"] --> C["Satu TCP Connection"]
    C --> A["HTTP/2 Stream A"]
    C --> D["HTTP/2 Stream B"]
    C --> E["HTTP/2 Stream C"]
    A --> S["Server"]
    D --> S
    E --> S
```

Frame beberapa stream dapat diinterleave.

Berbeda dari HTTP/1 yang sering membutuhkan beberapa connection untuk request paralel.

---

## 44. Flow Control

HTTP/2 memiliki mekanisme flow control.

Tujuannya adalah mengatur jumlah data yang dikirim sehingga receiver tidak kewalahan.

---

## 45. Stream Prioritization

Client dapat memberi prioritas relatif antarstream.

Misalnya resource yang lebih penting dapat diberi prioritas dibanding resource lain sesuai mekanisme protocol.

---

## 46. Header Compression

HTTP headers sering berulang:

```http
Host: ...
Cookie: ...
User-Agent: ...
```

HTTP/2 menyediakan header compression untuk mengurangi overhead metadata yang berulang.

---

## 47. Server Push

Materi mencantumkan **server push** sebagai fitur HTTP/2.

Konsep:

```text
Client meminta HTML
      ↓
Server mengirim HTML
+ resource lain
```

Untuk UTS, pahami server push sebagai salah satu fitur yang diperkenalkan dalam HTTP/2 pada materi.

---

# BAGIAN P — MULTIPLE VS SINGLE CONNECTION

## 48. HTTP/1

Materi menjelaskan request paralel HTTP/1 umumnya menggunakan beberapa TCP connection.

```text
Client
  |-- TCP 1 --> Server
  |-- TCP 2 --> Server
  |-- TCP 3 --> Server
```

Ketika batas connection tercapai, request lain menunggu.

---

## 49. HTTP/2

HTTP/2:

```text
Client
  |
Single TCP Connection
  |
  +-- Stream 1
  +-- Stream 2
  +-- Stream 3
  |
Server
```

Multiplexing memungkinkan beberapa stream berbagi satu TCP connection.

---

# BAGIAN Q — HTTPS

## 50. Apa itu HTTPS?

Materi mendeskripsikan HTTPS sebagai:

```text
HTTP
 over
TLS
 over
TCP
```

HTTPS menggunakan HTTP application data melalui channel yang diamankan TLS.

---

## 51. Connection Setup HTTPS

Sebelum HTTP application data dikirim, materi menjelaskan adanya:

```mermaid
flowchart TD
    A["TCP three-way handshake"] --> B["TLS handshake dan verifikasi sertifikat"]
    B --> C["Koneksi terlindungi"]
    C --> D["HTTP application data dikirim"]
```

Konsep:

```text
Client
  |
TCP connection
  |
TLS security negotiation
  |
protected HTTP
  v
Server
```

---

# 52. Hubungan Seluruh Materi

```mermaid
flowchart TD
    H["HTTP"] --> R["Request / Response"]
    H --> M["Methods"]
    H --> S["Status Codes"]
    H --> HD["Headers"]
    H --> ST["State via cookie / session"]
    H --> V["Versi Protocol"]
    V --> H1["HTTP/1.x"]
    V --> H2["HTTP/2"]
    H --> TLS["HTTPS via TLS"]
```

---

# 53. Yang Perlu Diingat untuk UTS

> [!important]
> 1. HTTP sebagai request-response protocol.
> 2. Statelessness.
> 3. Struktur request dan response.
> 4. Request line vs status line.
> 5. Header dan message body.
> 6. Browser dapat mengambil resource tambahan.
> 7. GET vs POST.
> 8. Form encoding.
> 9. HEAD.
> 10. PUT, DELETE, TRACE.
> 11. OPTIONS, CONNECT, PATCH.
> 12. Kategori status code 1xx–5xx.
> 13. `Host`, `User-Agent`, `Referer`.
> 14. `Location`, `Content-Type`, `Content-Length`, `Last-Modified`.
> 15. Virtual hosting.
> 16. HTTP authentication.
> 17. Cookie dan session management.
> 18. `If-Modified-Since` dan caching.
> 19. HTTP/1.0 vs HTTP/1.1.
> 20. Persistent connection.
> 21. Pipelining dan head-of-line blocking.
> 22. Optimisasi HTTP/1.1.
> 23. HTTP/2 multiplexing.
> 24. Flow control, prioritization, header compression, server push.
> 25. HTTPS = HTTP over TLS over TCP menurut materi.

## Mini Latihan

1. Mengapa HTTP disebut stateless?
2. Apa perbedaan struktur HTTP request dan response?
3. Mengapa satu halaman dapat memicu banyak request?
4. Apa perbedaan GET dan POST dalam materi?
5. Apa fungsi HEAD?
6. Mengapa `Host` penting pada virtual hosting?
7. Bagaimana cookie membantu session management?
8. Mengapa persistent connection lebih efisien?
9. Apa masalah head-of-line blocking?
10. Bagaimana multiplexing HTTP/2 berbeda dari multiple TCP connection HTTP/1?
