# IF3110 — GraphQL

> [!abstract] Gambaran Materi
> GraphQL adalah pendekatan API berbasis **typed schema**. Client menuliskan operation dan memilih field yang dibutuhkan. Materi membahas motivasi GraphQL, schema dan type system, Query, Mutation, Subscription, resolver, N+1 problem, authorization, query cost, error, documentation, dan evolution.

---

# BAGIAN A — MOTIVASI GRAPHQL

## 1. Masalah pada REST/API Consumption

Materi memulai dengan dua masalah umum:

1. **Over-fetching**
2. **Under-fetching**

GraphQL menawarkan field selection dan traversal relationship melalui schema untuk membantu mengatasi keduanya.

---

## 2. Over-Fetching

Over-fetching terjadi ketika client menerima lebih banyak data daripada yang dibutuhkan.

Misalnya page hanya membutuhkan:

```text
product.name
product.price
```

Tetapi response:

```json
{
  "id": "P101",
  "name": "Travel Mug",
  "price": 100000,
  "description": "...",
  "seller": {
    "id": "S1",
    "name": "Maya"
  },
  "reviews": []
}
```

Sebagian field tidak digunakan.

Dengan GraphQL:

```graphql
{
  product(id: "P101") {
    name
    price
  }
}
```

Client meminta field yang benar-benar diperlukan.

---

## 3. Under-Fetching

Under-fetching terjadi ketika satu response belum memberikan data yang dibutuhkan sehingga client harus melakukan request tambahan.

Contoh:

```http
GET /products/P101
```

menghasilkan:

```json
{
  "id": "P101",
  "sellerId": "S1"
}
```

Lalu client perlu:

```http
GET /sellers/S1
```

GraphQL dapat meminta relationship dalam satu operation:

```graphql
{
  product(id: "P101") {
    name
    seller {
      name
    }
  }
}
```

> [!note]
> Materi juga mengakui REST dapat menyediakan field selection/expansion atau desain endpoint lain. GraphQL bukan satu-satunya cara menyelesaikan masalah tersebut.

---

# BAGIAN B — APA ITU GRAPHQL?

## 4. GraphQL sebagai Typed API System

Materi menjelaskan GraphQL menyediakan:
- typed schema,
- language untuk menuliskan operation,
- execution rules.

Server mengimplementasikan operation menggunakan database/service miliknya sendiri.

GraphQL **tidak membutuhkan graph database**.

---

## 5. Tiga Operation Utama

### Query
Membaca data.

### Mutation
Meminta perubahan.

### Subscription
Menerima result/update seiring event terjadi.

Ringkas:

```mermaid
flowchart TD
    G["GraphQL Operation"] --> Q["Query: Read"]
    G --> M["Mutation: Change"]
    G --> S["Subscription: Updates"]
```

---

# BAGIAN C — SCHEMA SEBAGAI PUBLIC CONTRACT

## 6. Schema

Contoh:

```graphql
type Seller {
  id: ID!
  name: String!
}

type Product {
  id: ID!
  name: String!
  seller: Seller
}
```

Schema mendeskripsikan:
- type,
- field,
- relationship.

Client hanya dapat meminta field yang tersedia dalam schema.

---

## 7. Client Tidak Memilih Arbitrary Database Column

GraphQL schema bukan interface langsung ke table database.

```mermaid
flowchart LR
    C["Client Query"] --> S["GraphQL Schema"]
    S --> R["Resolvers"]
    R --> DB[("Database")]
    R --> API["REST / Other Service"]
    R --> CACHE["Cache"]
```

Client meminta domain field yang dipublikasikan schema.

Resolver menentukan bagaimana field tersebut diperoleh.

---

# BAGIAN D — RESOLVER

## 8. Apa itu Resolver?

Resolver menyediakan data untuk field GraphQL.

Contoh:

```text
Product.seller
     |
     v
Resolver
     |
     +--> Database
     +--> REST API
     +--> Service
```

Schema mengatakan field **apa** yang tersedia.

Resolver menentukan **bagaimana** data field tersebut didapatkan.

---

## 9. Resolver dan Abstraction

Karena resolver menjadi lapisan penghubung, backend bebas mengambil data dari:
- SQL database,
- service lain,
- cache,
- API,
- memory.

Public schema tidak harus mencerminkan storage internal.

---

# BAGIAN E — TYPE SYSTEM

## 10. Built-In Scalar

Materi menyebut:
- `String`
- `Int`
- `Float`
- `Boolean`
- `ID`

Contoh:

```graphql
type Product {
  id: ID!
  name: String!
  price: Float!
}
```

Scalar adalah value dasar.

---

## 11. Object Type

Object mengelompokkan output field.

```graphql
type Product {
  id: ID!
  name: String!
  seller: Seller
}
```

Client dapat membuat nested selection pada object.

---

## 12. Enum

Enum membatasi value pada set yang diberi nama.

```graphql
enum OrderStatus {
  PLACED
  SHIPPED
  DELIVERED
}
```

Keuntungan:
- allowed value jelas,
- contract lebih eksplisit.

---

## 13. Input Object

Input object mengelompokkan value yang diberikan client.

```graphql
input PlaceOrderInput {
  cartId: ID!
}
```

Digunakan pada operation:

```graphql
placeOrder(
  input: PlaceOrderInput!
)
```

Ini membuat input lebih terstruktur ketika jumlah field bertambah.

---

## 14. Custom Scalar

Schema dapat mendefinisikan scalar custom:

```graphql
scalar DateTime
```

Materi menekankan parsing/serialization custom scalar perlu didokumentasikan.

Client harus mengetahui format yang diharapkan.

---

# BAGIAN F — NULLABILITY DAN LIST

## 15. Nullability

Tanda `!` berarti **non-null**.

```graphql
Product
```

berarti value dapat null.

```graphql
Product!
```

berarti server menjanjikan value tidak null.

Nullability adalah bagian dari public contract.

---

## 16. List Type

Contoh:

| Type | Makna |
|---|---|
| `Product` | Product atau null |
| `Product!` | Product non-null |
| `[Product]` | List dapat null, item dapat null |
| `[Product!]!` | List non-null dan item non-null |

Perhatikan posisi `!`.

---

## 17. Mengapa Nullability Penting?

Misalnya:

```graphql
product(
  id: ID!
): Product
```

Artinya:
- `id` wajib diberikan,
- result `Product` dapat null.

Null dapat digunakan ketika resource tidak ditemukan/tidak tersedia sesuai contract.

---

# BAGIAN G — QUERY

## 18. Query Schema

```graphql
type Query {
  product(
    id: ID!
  ): Product
}
```

Ini mendefinisikan entry point untuk membaca product.

---

## 19. Query Operation

```graphql
query ProductPage(
  $productId: ID!
) {
  product(
    id: $productId
  ) {
    id
    name
    seller {
      name
    }
  }
}
```

Client memilih:
- product,
- field `id`,
- field `name`,
- nested seller name.

---

## 20. Variables

Runtime value dipisahkan dari query document.

```json
{
  "productId": "P101"
}
```

Keuntungan:
- query lebih reusable,
- value tidak harus ditulis langsung di operation text.

---

## 21. Selection Set

Bagian:

```graphql
{
  id
  name
  seller {
    name
  }
}
```

adalah selection set.

Selection set menentukan field output yang diminta client.

---

## 22. Query Response

Response:

```json
{
  "data": {
    "product": {
      "id": "P101",
      "name": "Travel Mug",
      "seller": {
        "name": "Maya's Shop"
      }
    }
  }
}
```

Bentuk `data` mengikuti selection set.

Ini salah satu karakteristik utama GraphQL.

---

# BAGIAN H — MUTATION

## 23. Mutation Schema

Materi memberi pola:

```graphql
input PlaceOrderInput {
  cartId: ID!
}

type PlaceOrderPayload {
  order: Order
  userErrors:
    [CheckoutError!]!
}

type Mutation {
  placeOrder(
    input: PlaceOrderInput!
  ): PlaceOrderPayload!
}
```

Input dan output sama-sama typed.

---

## 24. Identity Tidak Harus Menjadi Input

Materi menekankan customer identity dapat diperoleh dari authentication context.

Jadi mutation input dapat berisi:

```graphql
{
  cartId
}
```

tanpa meminta user mengirim arbitrary customer ID yang tidak semestinya.

---

## 25. Mutation Operation

```graphql
mutation Checkout(
  $input: PlaceOrderInput!
) {
  placeOrder(
    input: $input
  ) {
    order {
      id
      status
    }

    userErrors {
      code
      message
    }
  }
}
```

Variables:

```json
{
  "input": {
    "cartId": "K12"
  }
}
```

---

## 26. Mutation Success

Contoh:

```json
{
  "data": {
    "placeOrder": {
      "order": {
        "id": "O1",
        "status": "PLACED"
      },
      "userErrors": []
    }
  }
}
```

Business operation berhasil dan tidak ada expected error.

---

## 27. Business Failure

Contoh:

```json
{
  "data": {
    "placeOrder": {
      "order": null,
      "userErrors": [
        {
          "code":
            "OUT_OF_STOCK",
          "message":
            "Item unavailable"
        }
      ]
    }
  }
}
```

Expected business failure dapat dimodelkan sebagai typed result.

---

## 28. Mengapa Typed Business Error Berguna?

Client dapat membedakan:
- success,
- expected business issue,
- unexpected server failure.

Daripada hanya menerima string error bebas, code/error field dapat menjadi bagian contract.

---

# BAGIAN I — SUBSCRIPTION

## 29. Subscription Schema

```graphql
type Subscription {
  orderStatusChanged(
    orderId: ID!
  ): OrderStatusEvent!
}

type OrderStatusEvent {
  status: String!
  occurredAt: String!
}
```

Subscription mendefinisikan stream update terkait event.

---

## 30. Subscription Operation

```graphql
subscription TrackOrder(
  $id: ID!
) {
  orderStatusChanged(
    orderId: $id
  ) {
    status
    occurredAt
  }
}
```

Jika order berubah, client dapat menerima update.

---

## 31. Query vs Subscription

### Query

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: Query request
    S-->>C: Satu hasil query
```

### Subscription

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Subscription Server
    C->>S: Subscribe order status
    S-->>C: Update 1
    S-->>C: Update 2
    S-->>C: Update 3
```

Subscription digunakan untuk data yang berubah seiring waktu.

---

## 32. Reconnection

Materi mengingatkan setelah connection terputus dan tersambung kembali, client perlu mengambil current status karena event mungkin terlewat.

```text
disconnect
   ↓
events happen
   ↓
reconnect
   ↓
fetch current state
```

Subscription tidak otomatis menjamin semua event selalu diterima tanpa mekanisme tambahan.

---

# BAGIAN J — RESOLVER PERFORMANCE

## 33. N+1 Problem

Misalnya query mengambil 20 product:

```graphql
{
  products {
    name
    seller {
      name
    }
  }
}
```

Implementation naif:

```mermaid
flowchart TD
    Q["Query daftar 20 products"] --> P["1 query products"]
    P --> N["20 nested seller resolver calls"]
    N --> S["20 query seller"]
    S --> RESULT["Total: 21 data-source operations"]
```

Ini disebut **N+1 problem**.

---

## 34. Mengapa N+1 Terjadi?

Resolver nested dapat dijalankan untuk setiap parent item.

```text
Product 1 -> seller resolver
Product 2 -> seller resolver
Product 3 -> seller resolver
...
```

Jika setiap resolver membuat query sendiri, jumlah query meningkat seiring jumlah item.

---

## 35. Batching

Solusi:

```mermaid
flowchart TD
    P["20 Product records"] --> I["Kumpulkan seller IDs"]
    I --> B["Satu batch lookup sellers"]
    B --> R["Pasangkan seller ke product"]
    R --> O["Total: 2 queries, bukan 21"]
```

Hasil:

```text
1 products query
1 sellers query
```

lebih efisien daripada query per item.

---

## 36. Satu GraphQL Request Bisa Mahal

Satu HTTP request GraphQL dapat menghasilkan banyak backend call.

```mermaid
flowchart TD
    G["Satu GraphQL Request"] --> R["Resolver Execution"]
    R --> D[("DB Query")]
    R --> S["Service Call"]
    R --> N["Nested Resolvers"]
    N --> B["Batching / cache"]
```

Karena itu jangan menilai cost hanya berdasarkan jumlah network request dari client.

---

## 37. Measure Resolver Time

Materi menekankan pentingnya mengukur:
- data-source calls,
- resolver time.

Performance bottleneck dapat terjadi di nested resolver, bukan hanya HTTP transport.

---

# BAGIAN K — AUTHORIZATION

## 38. Schema Bukan Authorization

Schema:

```graphql
order(
  id: ID!
): Order
```

hanya mengatakan field tersedia.

Schema tidak menjawab:

> Apakah user ini boleh membaca order tersebut?

Authorization tetap harus diterapkan server.

---

## 39. Banyak Data Path

Data yang sama dapat diakses melalui beberapa jalur:

```text
Query.order
Customer.orders
Subscription
```

Jika permission hanya dicek pada satu root field, jalur lain dapat menjadi celah.

---

## 40. Authorization pada Setiap Path

Materi menekankan shared authorization/business logic.

Konsep:

```mermaid
flowchart TD
    R["Any Resolver Path"] --> A["Shared Authorization Rule"]
    A --> P{"Memiliki izin?"}
    P -->|"Tidak"| D["Deny / Error"]
    P -->|"Ya"| DATA["Return Data"]
```

Ownership/resource permission perlu dipastikan di semua path relevan.

---

# BAGIAN L — QUERY COST

## 41. Maximum Collection Size

Collection tidak boleh tanpa batas.

Buruk:

```graphql
products: [Product!]!
```

jika dapat mengembalikan data sangat besar.

Lebih aman menggunakan pagination/limit.

---

## 42. Query Depth

Query dapat sangat nested:

```graphql
customer {
  orders {
    items {
      product {
        seller {
          ...
        }
      }
    }
  }
}
```

Semakin dalam query, semakin besar potensi execution cost.

Server dapat membatasi maximum depth.

---

## 43. Estimated Query Cost

Depth saja tidak cukup.

Dua field dengan depth sama dapat memiliki cost berbeda:
- scalar field murah,
- large collection mahal,
- external service call mahal.

Server dapat menghitung estimated cost berdasarkan field dan ukuran collection.

---

## 44. Execution Deadline

Materi juga menyebut execution deadline sebagai control.

Query yang terlalu lama dapat dihentikan sesuai policy.

---

## 45. Rate Limit Saja Tidak Cukup

Contoh:

```text
1 request sangat mahal
```

dapat membebani server lebih besar daripada banyak request ringan.

Karena GraphQL memungkinkan client memilih shape query, server perlu mengontrol **work per query**.

---

# BAGIAN M — ERROR

## 46. Expected Business Error

Expected error dapat dimasukkan ke typed payload:

```graphql
userErrors {
  code
  message
}
```

Ini membuat client dapat menangani business outcome secara eksplisit.

---

## 47. Unexpected Resolver Failure

Unexpected failure dapat muncul pada top-level:

```json
{
  "data": {
    "product": null
  },
  "errors": [
    {
      "message":
        "Internal error"
    }
  ]
}
```

GraphQL dapat mengembalikan `data` bersama `errors` sesuai execution dan nullability.

---

## 48. Partial Data

Jika sebagian field berhasil dan sebagian gagal, response dapat berisi partial data.

Konsep:

```text
Requested fields
├── field A -> success
├── field B -> failure
└── field C -> success
```

Nullability memengaruhi bagaimana failure menyebar dalam response.

---

# BAGIAN N — DOCUMENTATION

## 49. Schema sebagai Dokumentasi

Schema menunjukkan:
- type,
- field,
- argument,
- input,
- enum,
- nullability.

Consumer dapat memahami capability API dari schema.

---

## 50. Introspection

GraphQL mendukung introspection sehingga client/tool dapat mengetahui schema.

Namun materi mengingatkan introspection tidak otomatis menjelaskan:
- business semantics,
- authorization rules,
- operational limits.

Dokumentasi tetap dibutuhkan.

---

## 51. Example Operation

Selain schema, API sebaiknya memberi contoh:
- query,
- mutation,
- variables,
- response.

Dengan demikian consumer dapat memahami penggunaan real.

---

# BAGIAN O — EVOLUTION

## 52. Add Field secara Compatible

Menambah field biasanya tidak merusak client lama karena client hanya meminta field yang mereka gunakan.

Contoh:

```graphql
type Product {
  id: ID!
  name: String!
  rating: Float
}
```

Client lama yang tidak memilih `rating` tetap dapat bekerja.

---

## 53. Deprecation

Field lama dapat diberi:

```graphql
sellerName: String
  @deprecated(
    reason:
      "Use seller { name }"
  )
```

Ini memberi waktu consumer untuk migration.

---

## 54. Jangan Menghapus Field Mendadak

Flow yang lebih aman:

```mermaid
flowchart TD
    A["Tambah field baru"] --> B["Deprecate field lama"]
    B --> C["Consumer migrasi"]
    C --> D["Hapus field lama saat aman"]
```

Schema adalah public contract sehingga perubahan perlu dikelola.

---

# BAGIAN P — GRAPHQL PRACTICES

## 55. Typed Domain Schema

Materi menyarankan small typed domain schema.

Preferred:

```graphql
type Product {
  id: ID!
  name: String!
}
```

daripada mengekspos opaque JSON string.

Typed schema membuat capability dapat dipahami tool dan consumer.

---

## 56. Jangan Ekspos Table Secara Mentah

GraphQL API bukan direct database browser.

```text
Public Schema
    ≠
Raw Database Table
```

Schema seharusnya merepresentasikan domain contract.

---

## 57. Bounded Collection

Gunakan pagination/limit agar client tidak dapat meminta unbounded collection.

Contoh konsep:

```graphql
products(
  first: Int!
  after: String
): ProductConnection!
```

---

## 58. Batch Nested Access

Jika nested relation akan menghasilkan N+1, gunakan batching/request-scoped loading.

```text
Many IDs
   ↓
Batch
   ↓
One data-source call
```

---

## 59. Authorization pada Semua Data Path

Permission rule tidak boleh hanya ada di root query.

Data yang sama harus aman melalui:
- query,
- nested field,
- mutation,
- subscription.

---

# BAGIAN Q — GRAPHQL VS REST

## 60. Cara Berpikir REST

```text
Client
  |
Endpoint + HTTP Method
  |
Server menentukan representation
```

---

## 61. Cara Berpikir GraphQL

```text
Client
  |
GraphQL Operation
  |
Selection Set
  |
Schema + Resolver
  |
Response mengikuti selection
```

GraphQL memberi fleksibilitas field selection tetapi menambah kebutuhan:
- resolver management,
- batching,
- query cost control,
- schema governance.

---

# 62. Hubungan Seluruh Materi

```mermaid
flowchart TD
    SCH["Typed GraphQL Schema"] --> Q["Query"]
    SCH --> M["Mutation"]
    SCH --> S["Subscription"]
    Q --> RES["Resolvers"]
    M --> RES
    S --> RES
    RES --> SRC["Database / Services / Cache"]
    SRC --> OUT["Typed GraphQL Response"]
    AZ["Authorization"] -.-> RES
    COST["Query Cost Limits"] -.-> RES
```

---

# 63. Yang Perlu Diingat untuk UTS

> [!important]
> 1. Over-fetching.
> 2. Under-fetching.
> 3. GraphQL tidak membutuhkan graph database.
> 4. Typed schema.
> 5. Query, Mutation, Subscription.
> 6. Resolver.
> 7. Scalar.
> 8. Object.
> 9. Enum.
> 10. Input object.
> 11. Custom scalar.
> 12. Nullability dan `!`.
> 13. List type.
> 14. Query variables.
> 15. Selection set.
> 16. Response mengikuti query shape.
> 17. Typed mutation payload.
> 18. Business failure.
> 19. Subscription.
> 20. Reconnection/current state.
> 21. N+1 problem.
> 22. Batching.
> 23. Satu GraphQL request dapat mahal.
> 24. Schema bukan authorization.
> 25. Authorization pada semua data path.
> 26. Query depth.
> 27. Query cost.
> 28. Collection limit.
> 29. Expected vs unexpected error.
> 30. Partial data.
> 31. Introspection.
> 32. Compatible field addition.
> 33. Deprecation.

## Mini Latihan

1. Apa perbedaan over-fetching dan under-fetching?
2. Apa fungsi schema dan resolver?
3. Apa arti `Product!` dan `[Product!]!`?
4. Mengapa response GraphQL mengikuti selection set?
5. Bagaimana N+1 problem terjadi?
6. Mengapa satu GraphQL request belum tentu murah?
7. Mengapa schema tidak otomatis memberi authorization?
8. Apa perbedaan Query, Mutation, dan Subscription?
