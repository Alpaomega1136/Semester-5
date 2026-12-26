# IF3110 — REST API Design

> [!abstract] Gambaran Materi
> REST API Design tidak berhenti pada memilih URL dan HTTP method. API adalah **public contract** antara provider dan consumer. Materi membahas desain capability, resource, HTTP semantics, naming, pagination, error, security, compatibility, REST principles, OpenAPI, BOLA, concurrency control, caching, bulk operation, long-running operation, dan API gateway.

---

# BAGIAN A — MENGAPA API HARUS DIDESAIN?

## 1. API sebagai Contract

Bayangkan:

```http
GET /products
```

kadang menghasilkan:

```json
[
  {
    "id": "P1"
  }
]
```

tetapi ketika kosong menghasilkan:

```json
"No products"
```

Masalah:
- response type tidak stabil,
- client harus membuat special case,
- contract sulit dipercaya.

Desain API yang baik memberikan:
- input yang stabil,
- output yang stabil,
- error yang konsisten,
- migration path ketika berubah.

---

## 2. Downstream Cost dari API Buruk

Materi menunjukkan desain API buruk menimbulkan biaya pada consumer:
- parsing tambahan,
- banyak special case,
- security flaw,
- payload besar,
- migration sulit.

API yang sudah dipakai banyak consumer akan sulit diubah sembarangan.

Karena itu desain contract sebaiknya dilakukan sebelum implementation terlalu jauh.

---

# BAGIAN B — EMPAT LAYER API DESIGN

## 3. Gambaran Empat Layer

Materi mengorganisasi API Design ke empat layer:

1. **Does the Right Job**
2. **User Friendly & Interoperable**
3. **Real-World Constraints**
4. **Continuous Improvement**

Urutannya membantu memastikan API tidak hanya "technically works", tetapi benar-benar mendukung kebutuhan user.

---

# BAGIAN C — LAYER 1: DOES THE RIGHT JOB

## 4. Mulai dari User Need

Jangan mulai dari:

> "Endpoint apa yang ingin dibuat?"

Mulailah dari:

> "Apa yang ingin dilakukan user?"

Contoh library:
1. user mencari buku,
2. membaca detail,
3. meminjam buku,
4. menerima hasil.

Dari use case tersebut kita menemukan capability yang diperlukan.

---

## 5. Capabilities Canvas

Materi menggunakan pendekatan capabilities canvas untuk menelusuri:
- user,
- use case,
- step,
- input,
- success,
- failure/recovery,
- operation.

Contoh:

| User | Use Case | Operation |
|---|---|---|
| Member | Read book | `GET /books/{id}` |
| Member | Borrow book | `POST /loans` |
| Librarian | Update book | `PUT/PATCH /books/{id}` |

Tujuannya memastikan API mengikuti kebutuhan domain.

---

## 6. Input, Output, dan Failure

Setiap capability sebaiknya dipikirkan:
- input berasal dari mana?
- output dipakai siapa?
- bagaimana successful outcome?
- failure apa yang mungkin terjadi?

Contoh borrow book:

```text
Input:
member + book

Success:
loan created

Failure:
book unavailable
invalid member
permission denied
```

Dari sini baru ditentukan contract HTTP.

---

## 7. Resource dan HTTP Semantics

Contoh mapping pada materi:

### Read

```http
GET /books/b1
```

### Borrow

```http
POST /loans
```

### Replace / Modify

```http
PUT /books/b1
PATCH /books/b1
```

### Remove

```http
DELETE /reservations/r1
```

Pilih method berdasarkan intent operation.

---

# BAGIAN D — LAYER 2: USER FRIENDLY & INTEROPERABLE

## 8. Naming yang Konsisten

Gunakan vocabulary domain yang jelas.

Lebih mudah dipahami:

```json
{
  "status": "active",
  "dueDate": "2026-10-17"
}
```

dibanding nama yang terlalu singkat dan tidak jelas.

Naming API menjadi bagian komunikasi antara provider dan consumer.

---

## 9. Type dan Format

Contract perlu menjelaskan:
- type,
- units,
- precision,
- nullability,
- allowed values.

Contoh:

```json
{
  "amount": 100000,
  "currency": "IDR",
  "status": "active"
}
```

Consumer tidak seharusnya menebak arti atau unit data.

---

## 10. Pagination

Collection besar harus dibatasi.

### Offset Pagination

```text
?offset=40&limit=20
```

### Cursor Pagination

```text
?after=token&limit=20
```

Pemilihan model bergantung pada:
- ordering,
- perubahan data,
- access pattern.

Intinya, collection tidak sebaiknya dikembalikan tanpa bound.

---

## 11. Actionable Error

Error seharusnya menjelaskan kegagalan secara terstruktur.

Contoh:

```json
{
  "type":
    "urn:problem:invalid-input",
  "title":
    "Invalid input",
  "status": 400
}
```

Consumer perlu mengetahui:
- operation gagal,
- penyebab umum,
- apa yang dapat diperbaiki.

---

# BAGIAN E — LAYER 3: REAL-WORLD CONSTRAINTS

## 12. Security

API perlu mempertimbangkan:
- authentication,
- authorization,
- object-level permission,
- least exposure.

Tidak cukup hanya memastikan caller sudah login.

---

## 13. Efficiency

API perlu membatasi:
- collection size,
- query complexity,
- expensive operation,
- payload size,
- request frequency.

Materi menekankan bukan hanya jumlah request yang penting, tetapi juga **cost per request**.

---

## 14. Compatibility

Perubahan dapat merusak consumer.

Contoh:

```text
sts -> status
```

Jika client lama masih mencari `sts`, code mereka gagal.

Karena itu perubahan public contract perlu migration plan.

---

# BAGIAN F — LAYER 4: CONTINUOUS IMPROVEMENT

## 15. OpenAPI sejak Desain

Materi mendorong penggunaan OpenAPI contract sejak awal.

Contoh:

```yaml
paths:
  /loans:
    post:
      operationId:
        createLoan
```

Contract dapat direview sebelum implementation.

---

## 16. API Guideline

Tim dapat menyepakati:
- naming,
- error format,
- pagination,
- authorization rule,
- status code.

Guideline membantu API antar-team tetap konsisten.

---

## 17. Linting

Tool seperti Spectral dapat memeriksa rule tertentu.

Contoh:
- operation harus punya `operationId`,
- naming mengikuti pattern,
- response tertentu terdokumentasi.

Tetapi linting tidak memahami seluruh business requirement.

> [!important]
> Automation membantu consistency, tetapi human review tetap dibutuhkan.

---

# BAGIAN G — DASAR REST

## 18. Apa itu REST?

**REST = Representational State Transfer**

Materi menekankan REST adalah **architectural style**, bukan protocol.

HTTP adalah protocol yang sering digunakan untuk implementasi REST.

```text
REST -> architectural constraints
HTTP -> communication protocol
```

---

## 19. Resource

Dalam REST, data/system object diperlakukan sebagai **resource**.

Contoh:
- product,
- customer,
- order,
- loan.

Setiap resource dapat memiliki URI.

```text
/products/P101
/customers/C7
/orders/O55
```

---

## 20. URI dan Method

Contoh:

```http
GET /products/P101
```

URI menjawab:

> resource mana?

Method menjawab:

> operation apa yang diminta?

Pemisahan ini menjadi dasar uniform interface.

---

# BAGIAN H — REST DESIGN PRINCIPLES

## 21. Addressable Resource

Setiap resource yang perlu diakses memiliki URI.

```text
/products/P101
```

Client tidak perlu mengetahui lokasi database atau table internal.

---

## 22. Uniform Interface

Client menggunakan sekumpulan rule yang konsisten:
- HTTP method,
- URI,
- status code,
- representation.

Dengan cara ini consumer tidak perlu memahami implementation server.

---

## 23. Stateless Communication

Materi menjelaskan REST dapat berkomunikasi secara stateless.

Setiap request membawa context yang dibutuhkan.

```mermaid
flowchart LR
    C["Client"] -->|"Setiap request membawa context"| R["REST Request"]
    R --> S["Server"]
    S -->|"Resource state"| D[("Database")]
    S -->|"Response"| C
```

> [!important]
> Stateless bukan berarti server tidak boleh memiliki database. Persistent **resource state** tetap diperbolehkan.

---

## 24. HATEOAS

**Hypermedia As The Engine Of Application State**

Representation dapat memberi link/capability untuk state transition.

Contoh:

```json
{
  "id": "O55",
  "links": [
    {
      "rel": "self",
      "href": "/orders/O55"
    }
  ]
}
```

Hypermedia memberi petunjuk resource/action berikutnya.

---

# BAGIAN I — RESOURCE NAMING

## 25. Gunakan Noun

Lebih sesuai:

```text
/products
/orders
/customers
```

daripada:

```text
/getProducts
/createOrder
/deleteProduct
```

Action sudah diwakili oleh HTTP method.

---

## 26. Gunakan Collection + ID

Contoh:

```text
/products/P101
/orders/O55
```

Identifier ditempatkan setelah collection.

---

## 27. Stable Identifier

Identifier sebaiknya stabil.

Contoh:

```text
/products/P101
```

lebih stabil daripada identifier yang bergantung pada nama product jika nama tersebut dapat berubah.

---

## 28. Nested Resource

Contoh:

```text
/customers/C7/orders
```

menunjukkan relation customer dan orders.

Materi juga menunjukkan resource tetap dapat diakses dengan short path:

```text
/orders/O55
```

Nesting digunakan jika memberi context yang bermakna.

---

# BAGIAN J — PATH VS QUERY PARAMETER

## 29. Path Parameter

Digunakan untuk mengidentifikasi resource.

```text
/products/P101
```

Pertanyaan:

> resource mana?

---

## 30. Query Parameter

Digunakan untuk filter/sort/pagination atau variasi collection.

```text
/products?category=mugs&limit=20
```

Pertanyaan:

> bagaimana collection dicari/ditampilkan?

---

# BAGIAN K — SAFE DAN IDEMPOTENT

## 31. Safe

Method safe berarti intent request tidak meminta perubahan resource state.

Contoh utama:

```text
GET
HEAD
```

Incidental logging tidak mengubah intent method.

---

## 32. Idempotent

Idempotent berarti mengulang request identik menghasilkan intended final state yang sama.

Contoh:

```text
PUT
DELETE
```

Idempotent bukan berarti response selalu identik.

---

## 33. Tabel Method

Materi memberi framing:

| Method | Safe | Idempotent |
|---|---|---|
| GET | Ya | Ya |
| HEAD | Ya | Ya |
| QUERY | Ya | Ya |
| POST | Tidak | Tidak inherent |
| PUT | Tidak | Ya |
| PATCH | Tidak | Tergantung semantics |
| DELETE | Tidak | Ya |

---

# BAGIAN L — GET

## 34. GET

GET meminta representation tanpa meminta perubahan state.

```http
GET /products/P101
```

Collection:

```http
GET /products?category=mugs&limit=20
```

Jangan menggunakan GET untuk operation yang sebenarnya mengubah state.

---

# BAGIAN M — QUERY

## 35. HTTP QUERY Method

Materi membahas `QUERY` berdasarkan RFC yang dirujuk slide.

Tujuannya adalah safe/idempotent query dengan input pada request body.

Contoh:

```http
QUERY /products
Content-Type: application/json

{
  "category": "mugs",
  "priceMax": 100000
}
```

Target resource menentukan format query.

---

# BAGIAN N — POST

## 36. POST

POST mengirim representation/data untuk diproses.

```http
POST /orders
Content-Type: application/json

{
  "cartId": "K12"
}
```

POST dapat digunakan untuk create atau operation lain sesuai contract.

POST tidak inherent idempotent.

---

# BAGIAN O — PUT

## 37. PUT

PUT membuat atau mengganti representation target resource.

```http
PUT /seller-products/P101
Content-Type: application/json

{
  "name": "Travel Mug",
  "price": 95000
}
```

Materi menggambarkan PUT sebagai complete replacement dari target representation.

---

# BAGIAN P — PATCH

## 38. PATCH

PATCH melakukan partial modification.

```http
PATCH /seller-products/P101
Content-Type:
application/merge-patch+json

{
  "price": 90000
}
```

Perbedaan utama:
- PUT → replacement,
- PATCH → instructions/partial modification.

---

# BAGIAN Q — DELETE

## 39. DELETE

DELETE meminta penghapusan resource.

```http
DELETE /items/K12
```

Final intended state adalah resource/association tersebut tidak ada.

---

# BAGIAN R — STATUS CODE

## 40. Status Code sebagai Contract

Status code menjelaskan outcome operation.

Contoh yang dibahas:

| Code | Makna |
|---:|---|
| 200 | Success |
| 201 | Created |
| 204 | Success tanpa body |
| 400 | Invalid input |
| 401 | Authentication dibutuhkan |
| 403 | Authenticated tetapi tidak diizinkan |
| 404 | Resource unavailable |
| 409 | Conflict |
| 412 | Precondition failed |
| 429 | Too many requests |
| 500 | Server failure |

Consumer harus membaca status code, bukan hanya body.

---

# BAGIAN S — PROBLEM DETAILS

## 41. Consistent Error Response

Materi merekomendasikan **HTTP Problem Details** jika sesuai.

Contoh:

```json
{
  "type":
    "urn:problem:loan-conflict",
  "title":
    "Loan conflict",
  "status": 409,
  "detail":
    "Book unavailable"
}
```

Field umum:
- `type`,
- `title`,
- `status`,
- `detail`.

---

## 42. Jangan Bocorkan Internal Detail

Error response tidak seharusnya mengekspos:
- stack trace,
- SQL statement,
- secret,
- internal path.

Error harus berguna bagi consumer tetapi tetap aman.

---

# BAGIAN T — REPRESENTATION

## 43. Resource vs Representation

Resource:

```text
Product P101
```

Representation:

```json
{
  "id": "P101",
  "name": "Travel Mug"
}
```

JSON adalah representation, bukan resource itu sendiri.

---

## 44. `Content-Type`

```http
Content-Type:
application/json
```

menjelaskan format body.

---

## 45. `Accept`

Client dapat menyatakan representation yang diinginkan:

```http
Accept:
application/json
```

Materi menghubungkan hal ini dengan representation-oriented interaction.

---

# BAGIAN U — CRUD DAN REST

## 46. Contoh CRUD

```mermaid
flowchart TD
    API["REST Resource /products"] --> C["POST: Create"]
    API --> R["GET: Read"]
    API --> U["PUT / PATCH: Update"]
    API --> D["DELETE: Delete"]
```

Tetapi REST bukan sekadar "CRUD over HTTP"; materi juga menekankan addressability, statelessness, representation, dan hypermedia.

---

# BAGIAN V — VERSIONING

## 47. Breaking Change

Perubahan contract seperti:
- rename field,
- membuat input baru wajib,
- mengubah semantics,

dapat merusak consumer.

Tidak setiap perubahan internal membutuhkan API version baru.

---

## 48. Public API Version

Contoh:

```text
/v1/products/P101
/v2/products/P101
```

Version digunakan ketika consumer tidak dapat bermigrasi bersama dan breaking change tidak dapat dihindari.

---

## 49. Compatible Evolution

Lebih aman:
1. tambah field baru,
2. dokumentasikan,
3. consumer migrasi,
4. deprecate old behavior,
5. hapus sesuai migration plan.

Tujuannya meminimalkan gangguan consumer.

---

# BAGIAN W — OPENAPI

## 50. Apa itu OpenAPI?

OpenAPI Specification adalah API description format untuk REST API.

Dapat mendeskripsikan:
- endpoint,
- operation,
- parameter,
- request/response,
- schema,
- authentication.

---

## 51. OpenAPI Metadata

Contoh:

```yaml
openapi: 3.1.0

info:
  title: Library API
  version: 1.0.0
```

Bagian `info` menjelaskan metadata API.

---

## 52. Paths

```yaml
paths:
  /users:
    get:
      operationId:
        listUsers
```

`paths` mendeskripsikan endpoint dan method.

---

## 53. Parameters dan Schema

OpenAPI dapat menjelaskan:
- path parameter,
- query parameter,
- request body,
- response schema.

Contoh path:

```text
/loans/{loanId}
```

Path parameter wajib mempunyai value untuk membentuk target resource.

---

# BAGIAN X — API USABILITY

## 54. Filtering

```text
/products?category=software
```

Contract perlu menjelaskan filter yang tersedia dan semantics-nya.

---

## 55. Sorting

```text
/products?sort=price:asc
```

Dokumentasikan key dan direction yang didukung.

---

## 56. Pagination

### Offset

```text
?offset=40&limit=20
```

### Cursor

```text
?after=token&limit=20
```

Pagination mencegah collection response tumbuh tanpa batas.

---

## 57. Granularity dan Draft

Materi memberi contoh draft sebagai resource.

```mermaid
flowchart TD
    A["Create Draft Resource"] --> B["Update draft beberapa kali"]
    B --> C["Submit draft"]
    C --> D["Business workflow berikutnya"]
```

Daripada menyimpan conversational server state tersembunyi, draft dapat dimodelkan sebagai persistent resource.

---

# BAGIAN Y — SECURITY

## 58. Authentication

API perlu mengetahui identity caller sesuai security scheme.

---

## 59. Authorization

Setelah identity diketahui, API perlu memeriksa apakah caller boleh melakukan action.

```mermaid
flowchart TD
    I["Identity user"] --> CHECK{"Action diizinkan pada resource ini?"}
    A["Requested action"] --> CHECK
    R["Target resource"] --> CHECK
    CHECK -->|"Ya"| AL["Allow"]
    CHECK -->|"Tidak"| DN["Deny"]
```

---

## 60. Least Exposure

Jangan mengembalikan field yang consumer tidak perlukan.

Misalnya internal:
- secret,
- internal notes,
- database metadata.

Public representation sebaiknya hanya berisi data yang memang menjadi contract.

---

# BAGIAN Z — BOLA

## 61. Broken Object-Level Authorization

Contoh:

```text
Alice -> loan L1
Bob   -> loan L2
```

Jika Alice mengganti:

```http
GET /loans/L1
```

menjadi:

```http
GET /loans/L2
```

dan server tetap memberi data Bob, terjadi BOLA.

---

## 62. Mengapa Login Tidak Cukup?

Server tidak cukup memeriksa:

```text
"Apakah user login?"
```

Server juga harus memeriksa:

```text
"Apakah user ini boleh mengakses object ini?"
```

Authorization harus dilakukan pada resource level.

---

# BAGIAN AA — CONCURRENCY CONTROL

## 63. ETag dan `If-Match`

Masalah lost update:

```mermaid
sequenceDiagram
    participant A as Client A
    participant B as Client B
    participant S as Server
    A->>S: GET resource
    S-->>A: ETag v7
    B->>S: Update resource
    S-->>B: ETag v8
    A->>S: PATCH + If-Match v7
    S-->>A: 412 Precondition Failed
```

Client dapat membawa:

```http
If-Match: "v7"
```

Server hanya melakukan update jika current validator masih cocok.

Jika tidak:

```http
412 Precondition Failed
```

---

# BAGIAN AB — OAUTH SCOPE

## 64. Scope

Scope dapat membatasi capability access token.

Contoh:

```text
loans:read
loans:write
```

Tetapi scope tidak menggantikan:
- ownership check,
- object-level permission.

---

# BAGIAN AC — CACHING

## 65. HTTP Caching

Materi membahas cache policy seperti:

```http
Cache-Control:
max-age=600
```

atau:

```http
Cache-Control:
no-store
```

Caching dapat menurunkan:
- latency,
- network traffic,
- server load.

Tetapi policy harus sesuai sensitivitas dan freshness data.

---

# BAGIAN AD — QUOTA DAN COST

## 66. Rate / Quota Tidak Cukup

Materi menekankan:

```text
10 cheap request
```

tidak selalu lebih mahal dari:

```text
1 extremely expensive request
```

Karena itu API perlu membatasi **costly work**, bukan hanya jumlah call.

---

# BAGIAN AE — BULK OPERATION

## 67. Bulk Request

Beberapa operation dapat digabung.

Contoh result:

```json
[
  {
    "requestId": "a",
    "status": 201
  },
  {
    "requestId": "b",
    "status": 409
  }
]
```

Mixed outcome perlu ditampilkan per item agar consumer memahami mana yang berhasil dan gagal.

---

# BAGIAN AF — LONG-RUNNING OPERATION

## 68. Async Job

Jika operation memerlukan waktu lama:

```http
POST /reports
```

server dapat mengembalikan:

```http
202 Accepted
```

dan menyediakan job/status resource.

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: POST /reports
    S-->>C: 202 Accepted + status URL
    loop Polling status
      C->>S: GET /jobs/J1
      S-->>C: queued / running / completed
    end
```

---

# BAGIAN AG — API MANAGEMENT

## 69. API Management

API management mencakup:
- publishing,
- controlling,
- protecting,
- observing API.

Salah satu komponen umum adalah API Gateway.

---

## 70. API Gateway

Konsep:

```mermaid
flowchart TD
    C["Client"] --> G["API Gateway"]
    G --> AU["Authentication policy"]
    AU --> RL["Rate limiting"]
    RL --> ROUTE["Route to upstream"]
    ROUTE --> S["Backend Service"]
    G --> LOG["Logging / observability"]
```

Gateway menerapkan policy bersama sebelum request mencapai service.

---

## 71. Apache APISIX

Materi menggunakan APISIX sebagai contoh.

Konsep yang dibahas:
- Route,
- Upstream,
- Consumer,
- Plugin.

### Route
Memilih request.

### Upstream
Backend tujuan.

### Consumer
Identitas consumer API.

### Plugin
Menambahkan behavior seperti authentication/rate limit.

---

## 72. Authentication Plugin

Gateway dapat memeriksa API key.

```mermaid
flowchart TD
    R["Request"] --> Q{"API key valid?"}
    Q -->|"Tidak"| E["401 Unauthorized"]
    Q -->|"Ya"| S["Forward ke Upstream"]
```

---

## 73. Rate Limiting

Gateway dapat membatasi request berdasarkan:
- consumer,
- key,
- waktu,
- rule lain.

Jika limit terlewati, response dapat menggunakan:

```http
429 Too Many Requests
```

---

# 74. Hubungan Seluruh Materi

```mermaid
flowchart TD
    U["User Need"] --> C["Capability"]
    C --> R["Resource"]
    R --> H["URI + HTTP Method"]
    H --> P["Representation + Error Contract"]
    P --> S["Security + Efficiency"]
    S --> O["OpenAPI + Evolution"]
    O --> M["API Management"]
```

---

# 75. Yang Perlu Diingat untuk UTS

> [!important]
> 1. API sebagai contract.
> 2. Empat layer API design.
> 3. Capability sebelum endpoint.
> 4. REST = architectural style.
> 5. Resource dan URI.
> 6. Noun-based path.
> 7. Stable identifier.
> 8. Nested resource.
> 9. Path vs query parameter.
> 10. Uniform interface.
> 11. Stateless communication.
> 12. HATEOAS.
> 13. Safe vs idempotent.
> 14. GET, QUERY, POST, PUT, PATCH, DELETE.
> 15. Status code.
> 16. Problem Details.
> 17. Resource vs representation.
> 18. `Content-Type` dan `Accept`.
> 19. API versioning.
> 20. OpenAPI.
> 21. Filtering, sorting, pagination.
> 22. Authentication vs authorization.
> 23. BOLA.
> 24. ETag dan `If-Match`.
> 25. OAuth scope.
> 26. HTTP caching.
> 27. Request cost/quota.
> 28. Bulk operation.
> 29. Long-running operation.
> 30. API Gateway dan APISIX.

## Mini Latihan

1. Mengapa REST disebut architectural style dan bukan protocol?
2. Apa perbedaan path parameter dan query parameter?
3. Apa perbedaan safe dan idempotent?
4. Mengapa status code termasuk bagian API contract?
5. Apa perbedaan resource dan representation?
6. Mengapa authentication saja tidak mencegah BOLA?
7. Kapan API versioning dibutuhkan?
8. Apa peran API Gateway?
