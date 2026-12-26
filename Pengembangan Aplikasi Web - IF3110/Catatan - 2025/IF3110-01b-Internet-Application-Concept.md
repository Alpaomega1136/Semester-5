
# IF3110 — Internet Application Concept

> [!abstract] Gambaran Materi
> Materi ini memperkenalkan **Internet Application** dan **Web Application**, mulai dari distributed system, client-server, protocol komunikasi, komponen web, web programming, hingga arsitektur dan proses umum aplikasi web.

---

# BAGIAN A — INTERNET APPLICATION

## 1. Apa itu Internet Application?

Internet Programming adalah pemrograman aplikasi berbasis internet. Dua kata kunci pada materi adalah:

1. **Distributed System**
2. **Communication via Internet**

Artinya, komponen aplikasi dapat berada pada komputer atau lokasi berbeda dan menggunakan internet untuk berkomunikasi.

```mermaid
flowchart LR
    C["Client"] -->|"Komunikasi melalui internet"| I(("Internet"))
    I --> S["Server"]
    S -->|"Respons"| I
    I --> C
```

Berbeda dari program lokal, fungsi Internet Application dapat bergantung pada komunikasi dengan komponen lain melalui jaringan.

---

## 2. Karakteristik Internet Application

### Concurrency

Sistem perlu mampu menangani banyak pekerjaan pada waktu yang berdekatan, misalnya menerima banyak request, mengirim/menangkap data, dan melayani banyak client.

```mermaid
flowchart LR
    A["Client A"] --> S["Server"]
    B["Client B"] --> S
    C["Client C"] --> S
    S -->|"Menangani permintaan"| R["Proses secara concurrent"]
```

### Synchronization

Ketika banyak aktivitas berjalan, sistem membutuhkan koordinasi. Contohnya dua user mencoba mengubah resource yang sama atau beberapa proses harus dilakukan dalam urutan tertentu.

Synchronization menjaga agar aktivitas concurrent tidak menghasilkan state yang salah.

### Exception Handling

Kegagalan pada satu user/request seharusnya tidak merusak layanan user lain.

```text
Request A -> error
Request B -> tetap diproses
Request C -> tetap diproses
```

---

# BAGIAN B — DISTRIBUTED SYSTEM

## 3. Client-Server vs Peer-to-Peer

### Client-Server

- **Client** = service requester.
- **Server** = service provider.

```text
Browser
  |
request
  v
Server
  |
response
  v
Browser
```

Server menyediakan service atau data yang dapat digunakan banyak client.

### Peer-to-Peer

Pada P2P, setiap komponen dapat meminta sekaligus menyediakan service.

```mermaid
flowchart LR
    A["Peer A"] <--> B["Peer B"]
    B <--> D["Peer D"]
    D <--> C["Peer C"]
    C <--> A
    A <--> D
```

Perbedaan utamanya terletak pada pembagian role.

---

## 4. Stateless Client-Server

Pada stateless client-server, setiap interaksi dianggap independen.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: Request 1 (konteks lengkap)
    S-->>C: Response 1
    C->>S: Request 2 (diproses independen)
    S-->>C: Response 2
```

Request kedua tidak bergantung pada interaction state yang disimpan dari request pertama.

---

## 5. Stateful Client-Server

Pada stateful client-server, informasi mengenai interaction context disimpan.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: Login
    S->>S: Simpan interaction state
    S-->>C: Login berhasil
    C->>S: Request berikutnya
    S->>S: Gunakan context sebelumnya
    S-->>C: Response sesuai context
```

| Stateless | Stateful |
|---|---|
| Request independen | Request dapat memakai context sebelumnya |
| Context perlu dikirim lagi bila dibutuhkan | Context dapat dipertahankan |
| Mudah diproses secara independen | Cocok untuk interaction yang berkelanjutan |

---

## 6. RPC — Remote Procedure Call

RPC melihat komunikasi client-server seperti pemanggilan procedure pada sistem remote.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Remote Server
    C->>S: RPC: getUser(10)
    S->>S: Jalankan prosedur
    S-->>C: Return result
    Note over C,S: Network dapat menyebabkan latency atau timeout
```

Walaupun terlihat seperti function call, operasi remote tetap dapat mengalami network delay, timeout, atau kegagalan komunikasi.

---

## 7. N-Tier System

N-tier membagi aplikasi menjadi beberapa tier.

```mermaid
flowchart TD
    A["Presentation Tier"] --> B["Business Tier"]
    B --> C[("Database Tier")]
    C -.->|"Data"| B
    B -.->|"Hasil"| A
```

- **Presentation**: tampilan/interaksi user.
- **Business**: aturan dan application logic.
- **Database**: penyimpanan data.

Pemisahan ini membantu mengorganisasi tanggung jawab aplikasi.

---

## 8. Trade-Off Client-Server

### Keuntungan
- computation dapat didistribusikan,
- client dapat mengakses remote service,
- client dan server dapat dikembangkan independen,
- server dapat menangani banyak request,
- data dapat disimpan secara terpusat atau terdistribusi.

### Tantangan
- communication delay,
- synchronization,
- concurrent/parallel processing pada server.

Semakin terdistribusi sistem, semakin penting koordinasi dan penanganan network.

---

# BAGIAN C — COMMUNICATION PROTOCOL

## 9. Apa itu Protocol?

Protocol adalah sekumpulan aturan yang disepakati oleh pihak yang berkomunikasi.

Protocol menentukan misalnya:
- format message,
- urutan message,
- arti message.

Tanpa protocol yang sama, client dan server tidak memiliki cara konsisten untuk menafsirkan data.

---

## 10. Application Protocol dan Transport Protocol

### Application Protocol

Menentukan aturan komunikasi pada tingkat aplikasi.

Contoh:
- HTTP,
- FTP,
- SMTP.

### Transport Protocol

Materi menggambarkan transport protocol sebagai mekanisme yang membantu membawa message melalui jaringan hingga ke tujuan.

Mata kuliah ini lebih menekankan **application protocol**, terutama HTTP.

---

## 11. Contoh Protocol di Internet

| Fungsi | Protocol |
|---|---|
| Web | HTTP |
| Naming | DNS |
| Email | SMTP, POP, IMAP |
| File transfer | FTP |
| Remote terminal | Telnet |
| Directory service | LDAP |
| Network monitoring | SNMP |
| Web service | SOAP |
| Voice/signaling | SIP, XMPP |

Setiap protocol memiliki aturan komunikasi dan tujuan berbeda.

---

# BAGIAN D — INTERNET-BASED VS WEB-BASED APPLICATION

## 12. Internet-Based Application

Menurut materi:
- dapat memakai berbagai Internet Application Protocol,
- dapat mendefinisikan protocol sendiri,
- server dapat berkomunikasi langsung dengan client,
- client dapat berupa standalone application atau bagian aplikasi lain.

---

## 13. Web-Based Application

Karakteristik:
- menggunakan HTTP,
- client berkomunikasi melalui Web Server,
- umumnya digunakan melalui browser.

```text
Browser
   |
  HTTP
   |
   v
Web Server
   |
Web Application
```

| Internet-based | Web-based |
|---|---|
| Cakupan lebih umum | Berbasis teknologi web |
| Dapat memakai berbagai protocol | Menggunakan HTTP |
| Client dapat standalone | Umumnya browser |
| Tidak harus melalui web server | Berkomunikasi melalui web server |

> [!important]
> Dalam framing materi, Web-based Application merupakan bentuk khusus dari Internet-based Application.

---

# BAGIAN E — KOMPONEN WEB

## 14. Teknologi Dasar Web Application

Materi memperkenalkan:
- Browser,
- Web Server,
- URL,
- HTTP,
- HTML,
- CSS,
- Web Programming.

Hubungan sederhananya:

```text
Browser
  |
URL + HTTP
  |
  v
Web Server
  |
HTML / CSS / data / script
  |
  v
Browser Render
```

---

## 15. Web Browser

Browser adalah software di sisi client yang:
- melakukan navigasi web,
- mengirim request,
- menerima resource,
- merender halaman.

Contoh pada materi:
- Chrome,
- Firefox,
- Opera,
- Safari,
- Lynx.

---

## 16. Web Server

Web server adalah software di sisi server yang menyediakan web document/resource.

Contoh:
- Apache,
- Nginx,
- IIS,
- Tomcat.

```text
Browser
  |
GET /index.html
  |
  v
Web Server
  |
index.html
  |
  v
Browser
```

---

## 17. URL

**URL (Uniform Resource Locator)** digunakan untuk menunjukkan lokasi/resource.

Contoh:

```text
http://www.itb.ac.id/campus-life/index.html
```

Contoh lain:

```text
http://www.google.com/search?hl=en&q=URL+RFC
```

Dari URL dapat terlihat bagian seperti:
- scheme/protocol,
- host,
- port,
- path,
- query.

---

## 18. HTTP

HTTP adalah protocol komunikasi web dengan pola request-response.

```text
Browser
  |
HTTP Request
  v
Server
  |
HTTP Response
  v
Browser
```

Satu halaman dapat memicu banyak request. Jika HTML mengandung:

```html
<img src="logo.gif">
```

browser akan melakukan request tambahan untuk `logo.gif`.

---

## 19. HTML

HTML digunakan untuk struktur dan isi web document.

```html
<html>
<head>
  <title>My Page</title>
</head>
<body>
  <p>Hello world!</p>
</body>
</html>
```

---

## 20. CSS

CSS menentukan style/presentation.

```css
p {
  font-family: Arial;
  text-decoration: underline;
}
```

```text
HTML = struktur
CSS  = tampilan
```

---

# BAGIAN F — TCP/IP DAN COMMUNICATION MODE

## 21. TCP dan UDP

Materi memperkenalkan:

### TCP
- connection-oriented.

### UDP
- datagram-oriented.

Keduanya berada pada lapisan komunikasi jaringan di bawah application protocol seperti HTTP.

---

## 22. Unicast, Multicast, Broadcast

### Unicast

```text
A ---> B
```

Satu sender ke satu receiver.

### Multicast

```text
      -> B
A --- -> C
      -> D
```

Satu sender ke sekelompok receiver.

### Broadcast

Satu sender mengirim ke seluruh target dalam broadcast scope.

---

# BAGIAN G — WEB PROGRAMMING

## 23. CGI

**CGI (Common Gateway Interface)** adalah pendekatan ketika web server menjalankan program server-side dan memakai output program tersebut sebagai bagian HTTP response.

```text
Browser
  |
Request
  v
Web Server
  |
Execute CGI Program
  |
Output
  v
Response
```

---

## 24. Server-Side Scripting

Contoh:
- PHP,
- ASP,
- JSP,
- Python.

Script dijalankan di server dan hasilnya dikirim ke browser.

```text
Browser
  |
request
  v
Server-side script
  |
generated output
  v
Browser
```

Browser tidak menerima source code server-side untuk dieksekusi.

---

## 25. Client-Side Scripting

Client-side script dijalankan browser.

Contoh utama:
- JavaScript.

Dapat digunakan untuk:
- memodifikasi document,
- menangani event,
- membuat XHR/network request,
- menjalankan logic interaktif.

---

## 26. Plug-In

Materi memperkenalkan teknologi seperti:
- Applet,
- ActiveX,
- Flash.

Browser menggunakan plugin untuk menjalankan content/program tertentu di sisi client. Bagian ini menunjukkan salah satu tahap evolusi web client.

---

# BAGIAN H — EVOLUSI WEB APPLICATION

## 27. Website vs Web Application

### Website
Kumpulan dokumen yang dapat diakses melalui internet.

### Web Application
Aplikasi client-server yang menggunakan web sebagai client interface dan internet sebagai communication medium.

```text
Web Server
   ↓
Web Application Server
```

Server tidak hanya menyajikan file, tetapi juga menjalankan application logic.

---

# BAGIAN I — TYPICAL WEB APPLICATION PROCESSING

## 28. Alur Umum Web App

```mermaid
flowchart TD
    A["HTTP Request"] --> B["Interpret / Process Request"]
    B --> C{"Akses diizinkan?"}
    C -->|"Tidak"| X["Error / penolakan"]
    C -->|"Ya"| D["Business Logic"]
    D --> E[("Data Access / Persistent Store")]
    E --> F["Customize Presentation"]
    F --> G["HTTP Response"]
```

Tidak semua request harus melalui seluruh tahap, tetapi diagram ini membantu memahami tanggung jawab aplikasi.

---

## 29. Request Context

Browser mengirim HTTP request dengan informasi seperti:
- URL,
- query string,
- request headers,
- request body,
- session information.

Contoh:

```http
POST /login HTTP/1.1
Host: example.com
Content-Type:
application/x-www-form-urlencoded

username=raymond
```

Server menggunakan context tersebut untuk menentukan proses yang harus dijalankan.

---

## 30. Controlling User Access

Authentication menjadi salah satu bagian request processing.

```text
Request
   |
authenticated?
 /      \
no      yes
|        |
deny     process
```

Konsep authentication dibahas lebih dalam pada materi State Handling & Authentication.

---

# BAGIAN J — WEB STACK

## 31. Apa itu Web Stack?

Web stack adalah kumpulan software yang diperlukan untuk menjalankan dan mengembangkan aplikasi web.

Komponen:
- Operating System,
- Web Server,
- Programming Language,
- Web Framework,
- Database Server.

Contoh:

### LAMP
```text
Linux
Apache
MySQL/MariaDB
PHP
```

### MEAN
```text
MongoDB
Express
Angular
Node.js
```

> [!important]
> Web Stack berbeda dengan Web Framework. Framework hanyalah satu komponen stack.

---

# BAGIAN K — WEB APPLICATION ARCHITECTURE

## 32. Logical Layers

Materi membagi aplikasi menjadi:

### Presentation Layer
Markup, template, CSS, dan presentation.

### Presentation/Page Logic
Logic yang berkaitan dengan page/interaksi.

### Business/Application Logic
Aturan utama aplikasi.

### Persistent Store
Penyimpanan data jangka panjang.

---

## 33. Website Architecture Sederhana

```text
Browser
   |
request
   v
Web Server
   |
web document
   v
Browser
```

Model ini cocok untuk website document-oriented.

---

## 34. Web Application Architecture

Aplikasi yang lebih kompleks dapat memiliki:

```mermaid
flowchart LR
    B["Browser"] --> W["Web Server"]
    W --> A["Application Logic"]
    A --> D[("Data Store")]
    D --> A
    A --> W
    W --> B
```

Komponen dapat berada pada satu mesin atau didistribusikan.

---

## 35. Mengapa Layering Penting?

Layering membantu:
- memisahkan tanggung jawab,
- memudahkan maintenance,
- mengurangi coupling,
- memungkinkan perubahan satu bagian tanpa selalu mengubah seluruh aplikasi.

```text
Presentation
    |
Business Logic
    |
Data Access
    |
Database
```

---

# BAGIAN L — COMMON ASPECTS IN WEB APPLICATION

## 36. Aspek Umum

Materi menyebut:
- Application Request Processing
- Authentication
- Authorization
- Caching
- Exception Management
- Logging & Instrumentation
- Navigation
- Page Layout
- Page Rendering
- Session Management
- Validation
- Internationalization
- User Experience

---

## 37. Authentication vs Authorization

### Authentication
Menentukan **siapa user**.

### Authorization
Menentukan **apa yang boleh dilakukan user**.

```text
Authentication
    ↓
Identity
    ↓
Authorization
    ↓
Permission
```

---

## 38. Caching

Caching menyimpan result/data sementara agar tidak selalu dihitung atau diambil ulang.

```text
Request
   |
Cache hit?
 /      \
yes      no
|         |
return    source
          |
        cache
```

Tujuannya antara lain menurunkan latency dan mengurangi load.

---

## 39. Validation

Validation memastikan input memenuhi aturan.

Contoh:
- required field tersedia,
- angka berada pada range valid,
- format email benar.

Server tetap perlu memvalidasi input yang diterimanya.

---

## 40. Session Management

Session management mempertahankan context user melalui beberapa request.

Contoh:
- login state,
- cart,
- workflow multi-step.

Mekanisme ini dibutuhkan karena HTTP pada level protocol bersifat stateless.

---

# BAGIAN M — EXERCISE: UNDER THE HOOD

## 41. Tujuan Exercise

Materi meminta mahasiswa mengamati komunikasi:
- FTP,
- HTTP,

menggunakan:
- Wireshark,
- Chrome DevTools,
- client/server testing.

Tujuannya adalah memahami apa yang terjadi pada jaringan, bukan hanya melihat UI.

---

## 42. Pertanyaan Exercise

Materi meminta membandingkan:
1. apa yang terjadi di network,
2. perbedaan FTP dan HTTP,
3. stateful protocol vs stateless protocol.

---

# 43. Hubungan Seluruh Materi

```mermaid
flowchart TD
    IA["Internet Application"] --> DS["Distributed System"]
    IA --> CP["Communication Protocol"]
    DS --> CS["Client-Server"]
    DS --> P2P["Peer-to-Peer"]
    CP --> HTTP["HTTP"]
    CP --> FTP["FTP"]
    WA["Web Application"] --> BR["Browser"]
    WA --> WS["Web Server"]
    WA --> HTTP
```

---

# 44. Yang Perlu Diingat untuk UTS

> [!important]
> 1. Internet Application dan dua keyword utamanya.
> 2. Concurrency, synchronization, exception handling.
> 3. Client-server vs peer-to-peer.
> 4. Stateless vs stateful client-server.
> 5. RPC.
> 6. N-tier.
> 7. Client-server trade-off.
> 8. Application protocol vs transport protocol.
> 9. Internet-based vs web-based application.
> 10. Browser dan web server.
> 11. URL dan HTTP.
> 12. HTML vs CSS.
> 13. TCP vs UDP.
> 14. Unicast, multicast, broadcast.
> 15. CGI, server-side, client-side, plugin.
> 16. Website vs web application.
> 17. Web stack vs framework.
> 18. Request context.
> 19. Presentation, business logic, persistent store.
> 20. Common aspects dalam web application.

## Mini Latihan

1. Mengapa concurrency penting pada Internet Application?
2. Apa perbedaan stateless dan stateful client-server?
3. Mengapa Web Application merupakan bentuk khusus Internet Application?
4. Apa peran browser dan web server?
5. Mengapa satu halaman HTML dapat menghasilkan banyak HTTP request?
6. Apa perbedaan server-side dan client-side scripting?
