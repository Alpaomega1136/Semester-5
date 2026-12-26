# IF3110 — State Handling & Authentication

> [!abstract] Gambaran Materi
> HTTP bersifat **stateless pada level protocol**, tetapi web application sering menjalankan task yang terdiri dari banyak request. Karena itu aplikasi membutuhkan state management. Materi membahas state pada URL/form/browser storage/cookie/session/database/file/object storage, lalu berlanjut ke authentication, authorization, opaque token, JWT, OAuth 2.0, dan OpenID Connect.

---

# BAGIAN A — MENGAPA STATE MANAGEMENT DIBUTUHKAN?

## 1. Task Dapat Melewati Banyak Page

Satu task web tidak selalu selesai dalam satu request.

Contoh:

```mermaid
flowchart LR
    A["Pilih mata kuliah"] --> B["Konfirmasi pilihan"]
    B --> C["Submit registrasi"]
    A -.->|"State diperlukan"| C
```

Pada tahap terakhir, aplikasi masih perlu mengetahui informasi dari tahap sebelumnya.

Karena itu ada state yang perlu dipertahankan.

---

## 2. Stateless HTTP

Materi menekankan:

> HTTP is stateless; no state is preserved between requests at protocol level.

Artinya:

```text
Request 1 -> Response 1
Request 2 -> Response 2
```

Protocol HTTP sendiri tidak otomatis menghubungkan kedua request sebagai satu session.

---

## 3. State Management

State management adalah proses mempertahankan state/page information.

State dapat disimpan:
- di browser/client,
- di server,
- di database,
- di file/object storage.

Materi memperkenalkan beberapa mekanisme:
- URL/query,
- form/hidden field,
- memory store,
- localStorage/sessionStorage,
- cookie,
- server-side session,
- database.

---

# BAGIAN B — STATE DI URL DAN FORM

## 4. URL sebagai State

Contoh:

```http
GET /courses?department=STEI&page=2
```

Nilai:

```text
department = STEI
page       = 2
```

dibawa ulang bersama request.

Di Go:

```go
q :=
    r.URL.Query()

department :=
    q.Get("department")

page :=
    q.Get("page")
```

---

## 5. Kelebihan URL State

Materi menjelaskan state pada URL:
- bertahan saat refresh,
- dapat dibookmark,
- dapat dibagikan sebagai link,
- cocok untuk filter/pagination/navigation state.

Contoh:

```text
/courses?department=STEI&page=2
```

Jika direfresh, query yang sama dikirim kembali.

---

## 6. Jangan Menaruh Secret di URL

Materi memperingatkan agar:
- password,
- session ID

tidak diletakkan dalam URL.

URL dapat terlihat pada:
- browser history,
- log,
- shared link,
- bookmark.

---

## 7. Form State

HTML:

```html
<form
  action="/register"
  method="post"
>
  <input
    name="username"
    required
  >

  <button>
    Register
  </button>
</form>
```

Server membaca value dari request body.

Pada Go:

```go
if err :=
    r.ParseForm();
    err != nil {
    http.Error(
        w,
        "Invalid form",
        http.StatusBadRequest,
    )
    return
}
```

---

## 8. Hidden Field

Contoh:

```html
<input
  type="hidden"
  name="offering_id"
  value="123"
>
```

Value tidak terlihat sebagai input normal tetapi tetap ikut dikirim.

Di server:

```go
offeringID :=
    r.PostForm.Get(
        "offering_id",
    )
```

> [!warning]
> Materi menegaskan hidden field **bukan security boundary**. User dapat mengubah value melalui DevTools/request modification. Server harus memverifikasinya.

---

# BAGIAN C — STATE DI BROWSER MEMORY

## 9. JavaScript Memory

State dapat disimpan pada variable JavaScript.

```javascript
let selectedCourseIds = [];
```

Contoh:
- selected items,
- temporary UI state,
- current form step.

Namun jika page reload, memory runtime dibuat ulang.

```mermaid
flowchart TD
    A["Page Reload"] --> B["JavaScript Runtime baru"]
    B --> C["In-memory state hilang"]
    C --> D["Bila perlu, pulihkan dari storage/server"]
```

---

## 10. Shared Store

Materi memberi contoh state store seperti Zustand.

Konsep:

```text
Component A ----\
                 > Shared Store
Component B ----/
```

State dan update action disimpan bersama sehingga banyak component dapat menggunakan state yang sama.

Tetapi jika hanya berada di memory, reload tetap menghapus state.

---

# BAGIAN D — BROWSER STORAGE

## 11. `localStorage`

Contoh:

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

Untuk object:

```javascript
localStorage.setItem(
  "selectedCourses",
  JSON.stringify(
    selectedCourses
  )
);
```

Membaca:

```javascript
const courses =
  JSON.parse(
    localStorage.getItem(
      "selectedCourses"
    ) ?? "[]"
  );
```

---

## 12. `sessionStorage`

Materi membandingkan:

| Storage | Lifetime umum |
|---|---|
| `sessionStorage` | Tab/page session |
| `localStorage` | Sampai dibersihkan/evicted |

Keduanya termasuk Web Storage pada browser.

---

## 13. Storage dan Origin

Materi menyebut Web Storage berkaitan dengan origin.

Data browser storage tidak otomatis menjadi bagian HTTP request.

Jika server membutuhkan value, JavaScript harus mengirimkannya.

```javascript
const theme =
  localStorage.getItem(
    "theme"
  );

fetch(
  "/preferences",
  {
    method: "POST",
    body: JSON.stringify(
      { theme }
    )
  }
);
```

---

# BAGIAN E — COOKIE

## 14. Cookie Menghubungkan Browser Storage dengan HTTP

Server dapat mengirim:

```http
Set-Cookie: theme=dark
```

Browser menyimpan cookie.

Request berikutnya dapat membawa:

```http
Cookie: theme=dark
```

Berbeda dengan localStorage, cookie dapat ikut dikirim dalam HTTP request sesuai scope/policy-nya.

---

## 15. Setting Cookie di Go

```go
http.SetCookie(
    w,
    &http.Cookie{
        Name:  "theme",
        Value: "dark",
    },
)
```

Materi menekankan cookie harus diset sebelum response selesai ditulis.

---

## 16. Membaca Cookie

```go
c, err :=
    r.Cookie("theme")
```

Client dapat menghapus atau mengubah cookie, sehingga server tidak boleh menganggap value cookie otomatis terpercaya.

---

## 17. Cookie Attributes

Materi membahas:

### `HttpOnly`
Membatasi akses melalui `document.cookie`.

### `Secure`
Cookie dikirim pada connection aman sesuai konfigurasi.

### `SameSite`
Membatasi pengiriman cookie pada cross-site context.

### `Path` / `Domain`
Menentukan scope request yang menerima cookie.

### Expiry / Max-Age
Menentukan lifetime.

> [!important]
> Security attribute cookie sangat penting, terutama untuk session identifier.

---

# BAGIAN F — SERVER-SIDE SESSION

## 18. Konsep Session

Model umum:

```mermaid
flowchart LR
    B["Browser: cookie session_id=abc"] -->|"Request"| S["Server"]
    S --> SS[("Session Store")]
    SS --> U["user_id, expiry, state"]
    U --> S
    S -->|"HTTP Response"| B
```

Browser menyimpan identifier, sedangkan session data disimpan di server.

---

## 19. Login Menggunakan Session

Alur pada materi:

```mermaid
sequenceDiagram
    participant U as Browser
    participant S as Server
    participant D as Session Store
    U->>S: POST /login + kredensial
    S->>S: Verify credentials
    S->>D: Create session
    D-->>S: Session ID
    S-->>U: Set-Cookie: session_id
    U->>S: GET /profile + Cookie
    S->>D: Lookup session
    D-->>S: Identity / state
    S-->>U: Profile response
```

Dengan mekanisme ini, user tidak perlu mengirim password pada setiap request.

---

## 20. Session ID Harus Sulit Ditebak

Materi menggunakan random bytes:

```go
var token [32]byte

if _, err :=
    rand.Read(
        token[:],
    );
    err != nil {
    ...
}
```

Kemudian:

```go
sid :=
    hex.EncodeToString(
        token[:],
    )
```

Session ID harus unpredictable.

---

## 21. Mengirim Session Cookie

```go
http.SetCookie(
    w,
    &http.Cookie{
        Name:  "session_id",
        Value: sid,
        Path:  "/",
    },
)
```

Browser kemudian mengirim cookie pada request berikutnya.

---

## 22. Resolve Session

Server membaca:

```go
c, err :=
    r.Cookie(
        "session_id",
    )
```

lalu mencari state pada session store.

Jika:
- cookie tidak ada,
- ID invalid,
- session tidak ditemukan,

server meminta login atau menolak request.

---

## 23. Session Expiry

Server perlu memeriksa lifetime session.

```mermaid
flowchart TD
    C["Cookie session_id diterima"] --> L["Lookup session"]
    L --> X{"Session ditemukan?"}
    X -->|"Tidak"| R["Tolak / login ulang"]
    X -->|"Ya"| E{"Belum expired?"}
    E -->|"Tidak"| R
    E -->|"Ya"| A["Lanjutkan request"]
```

Materi menekankan browser cookie expiry dan server-side session expiry merupakan dua pemeriksaan berbeda.

---

## 24. Limitasi In-Memory Session

Jika session disimpan hanya pada memory satu server:
- server lain tidak mempunyai state tersebut,
- restart menghapus session,
- scaling multi-instance lebih sulit,
- session tidak cocok untuk long-term persistent data.

Solusi deployment dapat memerlukan shared session store.

---

# BAGIAN G — DATABASE STATE

## 25. Mengapa Database?

Database digunakan untuk menyimpan, mengorganisasi, dan mengambil data secara persistent.

Berbeda dari memory/session:
- data tetap ada setelah restart,
- data dapat digunakan lintas request/user,
- cocok untuk application state jangka panjang.

---

## 26. `database/sql`

Go menyediakan interface:

```go
database/sql
```

Driver digunakan untuk berkomunikasi dengan DBMS seperti PostgreSQL.

Materi menunjukkan pola membuka database handle dan memeriksa connection menggunakan context.

---

## 27. Query Satu Record

Contoh konsep:

```go
err :=
    db.QueryRowContext(
        ctx,
        `
        SELECT title
        FROM course_offerings
        WHERE id = $1
        `,
        id,
    ).
    Scan(&title)
```

Server harus membedakan:
- record tidak ada,
- database failure.

---

## 28. Prepared / Parameterized Statement

Materi menekankan SQL dan input harus dipisahkan.

```go
db.QueryRowContext(
    ctx,
    `
    SELECT title
    FROM course_offerings
    WHERE id = $1
    `,
    offeringID,
)
```

Keuntungan:
- query reusable,
- SQL lebih bersih,
- user input dipisahkan dari query structure.

---

## 29. Query Banyak Record

```go
rows, err :=
    db.QueryContext(
        ctx,
        `
        SELECT id, title
        FROM course_offerings
        `,
    )
```

Hasil perlu diiterasi dan resource `rows` ditutup dengan benar.

---

## 30. CRUD

Operasi dasar:

```text
Create -> INSERT
Read   -> SELECT
Update -> UPDATE
Delete -> DELETE
```

Materi menekankan penggunaan `WHERE` dengan hati-hati pada DELETE agar record yang dihapus terkontrol.

---

## 31. Transaction

Jika satu business operation terdiri dari beberapa query yang harus konsisten, gunakan transaction.

```mermaid
flowchart TD
    B["BEGIN Transaction"] --> A["Query A"]
    A --> C["Query B"]
    C --> D{"Semua berhasil?"}
    D -->|"Ya"| COM["COMMIT"]
    D -->|"Tidak"| ROL["ROLLBACK"]
```

Jika gagal:

```text
ROLLBACK
```

Contoh materi berkaitan dengan pengecekan stock dan operasi lanjutan.

---

## 32. Connection Pool

Membuka connection baru untuk setiap request mahal.

Connection pool:

```mermaid
flowchart TD
    APP["Application"] --> POOL["DB Connection Pool"]
    POOL --> C1["Connection 1"]
    POOL --> C2["Connection 2"]
    POOL --> C3["Connection 3"]
    C1 --> DB[("Database")]
    C2 --> DB
    C3 --> DB
```

Pool memungkinkan connection digunakan kembali.

---

## 33. ORM

**ORM (Object-Relational Mapper)** memetakan struct/object aplikasi ke record database.

Contoh konsep:

```go
type Registration struct {
    ID         int64
    StudentID  int64
    OfferingID int64
}
```

Materi juga mengingatkan masalah **N+1 query** dapat terjadi pada ORM.

---

# BAGIAN H — FILE STATE

## 34. File Handling

State/data dapat disimpan atau dibaca dari file.

Operasi:
- create/open,
- read,
- write,
- close.

Materi menunjukkan pengolahan file/CSV dengan Go.

---

## 35. Error pada File

Aplikasi perlu menangani:
- file tidak ada,
- permission,
- storage penuh,
- data invalid.

Resource file juga perlu ditutup:

```go
defer file.Close()
```

---

## 36. Upload dan Parsing

Pola:

```text
User Upload
   ↓
Web App
   ↓
Store File
   ↓
Parse
   ↓
Insert to Database
```

Ini adalah salah satu cara memindahkan data dari file ke persistent database.

---

# BAGIAN I — OBJECT STORAGE

## 37. Apa itu Object Storage?

Object storage menyimpan data sebagai object.

Secara konsep:

```text
Object
├── Data
├── Metadata
└── Identifier
```

Cocok untuk:
- file besar,
- image,
- document,
- attachment.

---

## 38. Signed URL

Materi menunjukkan web app dapat meminta signed URL ke object storage.

### Upload

```mermaid
sequenceDiagram
    participant B as Browser
    participant A as Backend
    participant O as Object Storage
    B->>A: Request signed upload URL
    A-->>B: Signed URL + batas waktu
    B->>O: PUT file via signed URL
    O-->>B: Upload result
```

### Download

Flow serupa digunakan untuk signed download URL.

Signed URL memberikan access terbatas berdasarkan:
- object,
- operation,
- waktu.

---

# BAGIAN J — AUTHENTICATION & AUTHORIZATION

## 39. Authentication (AuthN)

Authentication menjawab:

> **Siapa user ini?**

Contoh:
- username/password,
- login provider,
- credential verification.

---

## 40. Authorization (AuthZ)

Authorization menjawab:

> **Apa yang boleh dilakukan user ini?**

Contoh:
- hanya mahasiswa terkait dapat melihat data sendiri,
- admin boleh mengubah data tertentu.

| Authentication | Authorization |
|---|---|
| Verifikasi identity | Verifikasi permission |
| Siapa user? | Boleh melakukan apa? |
| Login | Access control |

---

## 41. Password Verification

Materi menjelaskan saat login:
1. server mengambil password hash,
2. memverifikasi password,
3. membuat session hanya jika valid.

Materi menyebut adaptive password hashing seperti:
- Argon2id,
- scrypt,
- PBKDF2.

Password tidak diperlakukan sebagai data yang dikirim ulang pada setiap request.

---

# BAGIAN K — SESSION DAN TOKEN

## 42. Login dengan Server Session

```text
Credentials
   ↓
Verify
   ↓
Create Session
   ↓
Set session-ID cookie
   ↓
Later request
   ↓
Load session
```

Server kemudian menggunakan identity dari session untuk melakukan authorization.

---

## 43. Authentication, Authorization, Session, Token

Materi membedakan:

### Authentication
Membuktikan identity.

### Authorization
Memeriksa permission.

### Session
State yang dipertahankan antar-request.

### Token
Value/credential yang digunakan untuk mengidentifikasi session atau membawa claim tertentu.

Konsep-konsep tersebut dapat muncul bersama dalam satu aplikasi.

---

## 44. Opaque Token

Opaque token dapat berupa random identifier.

```text
a8f3c9...
```

Token tidak membawa informasi yang perlu dipahami client.

Server melakukan:
- lookup,
- introspection.

```text
Token
  |
lookup
  |
Server-side State
```

Session ID adalah contoh pola token opaque.

---

# BAGIAN L — BASIC AUTH DAN BEARER TOKEN

## 45. Basic Authentication

Request:

```http
Authorization:
Basic <credential>
```

Pada Go:

```go
username,
password,
ok :=
    r.BasicAuth()
```

Jika credential tidak valid, server dapat mengirim:

```http
WWW-Authenticate:
Basic realm="restricted"
```

---

## 46. Bearer Token

Request:

```http
Authorization:
Bearer <access-token>
```

Client hanya perlu membawa token.

Materi menekankan:
- possession matters,
- token jangan diletakkan di URL,
- hindari log/source code,
- gunakan transport yang aman.

---

## 47. Authorization di Handler

Setelah identity diketahui, server masih perlu memeriksa permission.

Contoh konsep:

```mermaid
flowchart TD
    S["Session/token valid"] --> U["Identity user"]
    U --> R["Resource yang diminta"]
    R --> P{"Memiliki izin?"}
    P -->|"Tidak"| E["403 Forbidden"]
    P -->|"Ya"| A["Proses action"]
```

Materi menegaskan ownership harus diperiksa pada server.

---

# BAGIAN M — JWT

## 48. Token Tidak Harus JWT

Materi membandingkan:

| Token | Bentuk | Verifikasi |
|---|---|---|
| Opaque token | Random identifier | Lookup / introspection |
| Signed JWT | Encoded claims + signature | Signature + required claims |

OAuth access token dapat opaque atau JWT.

OpenID Connect ID token menggunakan format JWT.

---

## 49. Struktur JWT

JWT secara umum:

```text
header
.
payload
.
signature
```

Contoh visual:

```text
xxxxx.yyyyy.zzzzz
```

Header dan payload di-encode, lalu signature melindungi integritas token sesuai mekanisme signing.

---

## 50. Decode vs Validate JWT

Materi menekankan perbedaan:

### Decode
Membaca isi header/payload.

### Validate
Memastikan token memang dapat dipercaya.

Validation mencakup hal seperti:
- signature,
- token profile,
- claim yang diwajibkan.

> [!danger]
> Bisa membaca isi JWT **bukan berarti JWT valid**.

---

# BAGIAN N — OAUTH 2.0

## 51. Apa itu OAuth?

Materi menjelaskan OAuth sebagai **delegated authorization protocol**.

Tujuannya memungkinkan aplikasi memperoleh access terbatas tanpa harus menerima password user secara langsung.

Konsep:

```mermaid
sequenceDiagram
    participant U as User
    participant C as Client App
    participant A as Authorization Server
    participant R as Resource Server
    U->>C: Ingin mengakses fitur
    C->>A: Minta delegated authorization
    A->>U: Minta consent / login
    U-->>A: Beri izin sesuai scope
    A-->>C: Access token
    C->>R: API Request + access token
    R-->>C: Protected resource (jika diizinkan)
```

---

## 52. Delegated Authorization

Contoh:
- aplikasi ingin membaca calendar user,
- user memberi izin,
- aplikasi menerima token dengan permission tertentu.

User tidak memberikan password account utama ke aplikasi tersebut.

---

## 53. Access Token

Access token digunakan untuk mengakses API/resource server sesuai permission yang diberikan.

Contoh:

```http
Authorization:
Bearer <access-token>
```

Authorization tetap dibatasi oleh scope dan rule resource server.

---

# BAGIAN O — OPENID CONNECT

## 54. OAuth vs OpenID Connect

Materi merangkum:

```text
OAuth -> delegates access
OIDC  -> standardizes identity/authentication information
```

OpenID Connect dibangun di atas konsep OAuth dan menambahkan identity layer.

---

## 55. Login melalui Provider

Flow konsep:

```text
Browser
   |
Login with Provider
   v
Identity Provider
   |
Authenticate User
   |
ID Token / result
   v
Application
```

Aplikasi kemudian dapat membuat local session sendiri.

---

## 56. ID Token, Access Token, Refresh Token

| Token | Consumer | Tujuan |
|---|---|---|
| ID Token | Client application | Evidence tentang user authentication |
| Access Token | Resource server/API | Akses sesuai permission |
| Refresh Token | Authorization server | Mendapat access token baru |

> [!important]
> Materi menegaskan ID token bukan pengganti API access token.

---

## 57. OIDC + Local Session

Materi menunjukkan OIDC dan server-side session dapat digunakan bersama.

```mermaid
sequenceDiagram
    participant B as Browser
    participant G as Go Backend
    participant P as Identity Provider
    B->>G: Mulai login OIDC
    G-->>B: Redirect ke provider
    B->>P: Login ke provider
    P-->>B: Redirect kembali dengan code
    B->>G: Callback berisi authorization code
    G->>P: Tukar code dan validasi token
    P-->>G: Token / identity information
    G->>G: Create local session
    G-->>B: Set-Cookie: local session
```

Provider token dapat tetap digunakan server untuk server-to-server API call bila dibutuhkan.

---

# 58. Hubungan Seluruh Materi

```mermaid
flowchart TD
    H["HTTP: stateless"] --> SM["State Management"]
    SM --> CL["Client state"]
    SM --> SV["Server state"]
    CL --> URL["URL / Form"]
    CL --> LS["Web Storage"]
    CL --> CK["Cookie"]
    SV --> SS["Server Session"]
    SV --> DB[("Database")]
    SV --> FS["File / Object Storage"]
    AUTH["Authentication"] --> ID["Identity"]
    ID --> AZ["Authorization"]
```

---

# 59. Yang Perlu Diingat untuk UTS

> [!important]
> 1. Stateless HTTP.
> 2. Mengapa state management dibutuhkan.
> 3. URL/query state.
> 4. Hidden field bukan security boundary.
> 5. JavaScript memory.
> 6. `sessionStorage` vs `localStorage`.
> 7. Web Storage tidak otomatis dikirim.
> 8. Cookie.
> 9. Cookie security attributes.
> 10. Server-side session.
> 11. Session ID random.
> 12. Session expiry.
> 13. Limitasi in-memory session.
> 14. Database sebagai persistent state.
> 15. Parameterized query.
> 16. Transaction.
> 17. Connection pool.
> 18. ORM dan N+1.
> 19. File handling.
> 20. Object storage dan signed URL.
> 21. Authentication vs Authorization.
> 22. Password verification.
> 23. Session vs token.
> 24. Basic Auth.
> 25. Bearer token.
> 26. Opaque token vs JWT.
> 27. Decode vs validate JWT.
> 28. OAuth.
> 29. OpenID Connect.
> 30. ID token vs access token vs refresh token.

## Mini Latihan

1. Mengapa HTTP stateless tetapi aplikasi tetap dapat mempertahankan login?
2. Mengapa hidden field harus tetap divalidasi server?
3. Apa perbedaan localStorage dan cookie terhadap HTTP request?
4. Mengapa session ID harus unpredictable?
5. Apa perbedaan persistent database state dan session state?
6. Apa perbedaan AuthN dan AuthZ?
7. Apa perbedaan opaque token dan JWT?
8. Apa perbedaan OAuth dan OpenID Connect?
