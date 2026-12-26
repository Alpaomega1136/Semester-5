# IF3110 — Go for Web Development

> [!abstract] Gambaran Materi
> Materi ini menjelaskan mengapa Go cocok digunakan untuk web/backend development, kelebihan dan trade-off-nya, concurrency menggunakan goroutine, execution model Go, serta bagaimana membuat HTTP server sederhana dengan standard library `net/http`.

---

# BAGIAN A — MENGAPA GO?

## 1. Keunggulan Go

Materi menyebut beberapa alasan memilih Go:

- **Compiled** → program dikompilasi menjadi binary.
- **Statically Typed** → banyak error type dapat ditemukan saat compile time.
- **Goroutines** → mendukung banyak concurrent task.
- **Standard Library yang kuat** → termasuk `net/http`.
- **Simple Language** → syntax dan feature sengaja dibuat relatif sederhana.

Untuk web backend, kombinasi performance, concurrency, dan standard library menjadi nilai utama.

---

## 2. Trade-Off Go

Materi juga menekankan bahwa Go tidak selalu unggul di semua aspek.

Trade-off yang dibahas:
- ecosystem lebih kecil daripada Node.js/Python,
- tidak se-"batteries-included" Django/Rails,
- error handling eksplisit dapat terasa verbose.

Contoh:

```go
result, err :=
    doSomething()

if err != nil {
    return err
}
```

Error harus dicek secara eksplisit.

---

# BAGIAN B — ASAL DAN TUJUAN DESAIN GO

## 3. Origin Story

Go dibuat di Google pada 2007 oleh:
- Robert Griesemer,
- Rob Pike,
- Ken Thompson.

Masalah yang ingin diselesaikan:
- large-scale distributed systems,
- compilation time yang lambat,
- concurrency yang sulit,
- dependency management yang kompleks.

---

## 4. Design Goals

Materi merangkum tujuan desain Go:

1. fast compilation,
2. simple syntax,
3. built-in concurrency,
4. static typing,
5. fast execution.

Jadi Go mencoba mengambil keseimbangan antara:
- performance,
- safety,
- simplicity.

---

# BAGIAN C — FILOSOFI SIMPLICITY

## 5. Bahasa yang Kecil

Materi menyebut Go memiliki jumlah keyword yang relatif sedikit.

Tujuannya:
- mudah dipelajari,
- code mudah dibaca,
- style konsisten,
- onboarding developer lebih cepat.

---

## 6. Explicit Error Handling

Go memilih error sebagai value yang diperiksa langsung.

```go
data, err :=
    loadData()

if err != nil {
    return err
}
```

Dibanding model exception, flow error terlihat langsung di code.

Keuntungan:
- error path eksplisit.

Kekurangan:
- banyak code `if err != nil`.

---

## 7. `gofmt`

Go memiliki formatting tool standar:

```text
gofmt
```

Tujuannya memastikan code style konsisten.

Dengan style otomatis, tim tidak perlu terlalu banyak berdebat tentang formatting.

---

# BAGIAN D — STRENGTH GO FOR WEB

## 8. Performance

Go dikompilasi menjadi machine code.

Materi menyoroti:
- execution cepat,
- startup cepat,
- single binary deployment.

Konsep deployment:

```mermaid
flowchart LR
    S["Go Source"] --> C["Compile"]
    C --> B["Executable Binary"]
    B --> D["Deployment"]
```

Tidak perlu membawa source code + interpreter sebagai model utama deployment.

---

## 9. Single Binary Deployment

Aplikasi Go dapat dibangun menjadi satu binary.

```text
app
```

Binary tersebut dapat dijalankan pada target environment yang sesuai.

Keuntungannya:
- deployment sederhana,
- dependency runtime lebih sedikit.

---

## 10. Concurrency dengan Goroutine

Goroutine adalah unit concurrency ringan.

Contoh:

```go
go doSomething()
```

Materi menggambarkan goroutine jauh lebih ringan dibanding membuat OS thread langsung untuk setiap pekerjaan.

Ini cocok untuk web server yang menangani banyak request concurrent.

---

## 11. Standard Library

Materi menekankan standard library Go sudah menyediakan banyak capability.

Untuk web:

```go
import "net/http"
```

Selain HTTP, standard library juga memiliki kemampuan seperti:
- JSON,
- template,
- crypto,
- utility lainnya.

Framework tidak wajib untuk membuat server sederhana.

---

## 12. Type Safety

Go adalah statically typed language.

Contoh:

```go
var age int = 20
```

Type dapat diperiksa saat compile time.

Manfaat:
- IDE autocomplete,
- refactoring lebih aman,
- contract function lebih jelas,
- error type tertentu ditemukan lebih awal.

---

# BAGIAN E — TRADE-OFF LEBIH LANJUT

## 13. Ecosystem

Materi membandingkan ecosystem Go dengan Node.js dan Python.

Go memiliki library/framework web, tetapi jumlah pilihan tertentu tidak sebanyak ecosystem yang lebih besar.

---

## 14. ORM

Go tidak menyediakan built-in ORM sebagai bagian bahasa/standard stack.

Pilihan yang disebut:
- `database/sql`,
- GORM.

Jadi developer dapat memilih SQL langsung atau abstraction tambahan.

---

## 15. Validation dan Form Handling

Materi menyebut Go tidak membawa built-in validation/form framework lengkap seperti framework "batteries-included".

Developer dapat:
- memproses sendiri,
- memakai package/library tambahan.

Ini memberi kontrol tetapi menambah keputusan desain.

---

# BAGIAN F — ADOPTION DAN FRAMEWORK

## 16. Real-World Adoption

Materi memberi contoh organisasi yang menggunakan Go pada berbagai sistem seperti:
- Google,
- Uber,
- Twitch,
- Dropbox,
- Cloudflare,
- American Express,
- Mercado Libre.

Poin utamanya adalah Go telah digunakan pada production service berskala besar.

---

## 17. Web Framework Go

Contoh pada materi:

### Standard Library

```text
net/http
```

### Gin
Framework minimal dan populer.

### Echo
Lightweight web framework.

### Fiber
Framework yang terinspirasi style Express.

> [!important]
> Framework bersifat pilihan. `net/http` sendiri sudah dapat digunakan untuk membangun web server.

---

# BAGIAN G — GO VS BAHASA LAIN

## 18. Perbandingan Konseptual

Materi memberikan perbandingan umum:

| Bahasa | Strength | Weakness |
|---|---|---|
| Go | Fast, safe, concurrent | Verbose, ecosystem lebih kecil |
| Node.js | Ecosystem besar, async | Single-threaded model, type safety |
| Python | Mudah, banyak library | Performance/concurrency limitations tertentu |
| Java | Mature, enterprise | Startup lebih lambat, verbose |
| Rust | Sangat cepat dan aman | Learning curve tinggi |

Tabel ini adalah framing perbandingan yang diberikan materi.

---

# BAGIAN H — KAPAN MEMILIH GO?

## 19. High-Concurrency Service

Go cocok ketika sistem menangani banyak concurrent operation.

Contoh yang disebut:
- chat,
- realtime service,
- network-heavy backend.

---

## 20. Microservices

Go menarik untuk microservice karena:
- startup cepat,
- binary relatif sederhana,
- deployment mudah,
- concurrency built-in.

---

## 21. Performance-Critical API

Jika API perlu menangani banyak traffic atau latency menjadi perhatian, performance Go dapat menjadi nilai penting.

---

## 22. Team yang Mengutamakan Simplicity

Go cocok untuk tim yang menghargai:
- code consistency,
- explicit behavior,
- static typing,
- syntax yang relatif sederhana.

---

# BAGIAN I — EXECUTION MODEL

## 23. Request dan Goroutine

Materi menggambarkan setiap request dapat ditangani dengan goroutine.

```mermaid
flowchart TD
    A["Request A"] --> G1["Goroutine A"]
    B["Request B"] --> G2["Goroutine B"]
    C["Request C"] --> G3["Goroutine C"]
    G1 --> SCH["Go Runtime Scheduler"]
    G2 --> SCH
    G3 --> SCH
```

Goroutine tidak identik dengan OS thread.

---

## 24. Multiplexing ke OS Thread

Goroutine dimultiplex ke sejumlah OS thread.

```mermaid
flowchart TD
    G1["Goroutine 1"] --> S["Go Scheduler"]
    G2["Goroutine 2"] --> S
    G3["Goroutine 3"] --> S
    G4["Goroutine 4"] --> S
    S --> T1["OS Thread 1"]
    S --> T2["OS Thread 2"]
```

Ini disebut model **M:N**:
- banyak goroutine,
- dijalankan pada sejumlah thread.

---

## 25. Blocking I/O

Jika satu goroutine sedang menunggu I/O:

```mermaid
flowchart LR
    G1["Goroutine A: menunggu DB"] --> DB[("Database I/O")]
    G2["Goroutine B"] --> RUN1["Tetap dapat dijalankan"]
    G3["Goroutine C"] --> RUN2["Tetap dapat dijalankan"]
```

goroutine lain dapat tetap melanjutkan pekerjaan.

Ini penting pada server yang banyak menunggu network/database I/O.

---

# BAGIAN J — EXECUTION MODELS

## 26. Process-per-Request

Model:

```text
Request
  ↓
New Process
```

Materi memberi contoh classic PHP/CGI tertentu.

Kekurangannya adalah biaya membuat process relatif besar.

---

## 27. Thread-per-Request

```text
Request A -> Thread A
Request B -> Thread B
```

Materi mengaitkannya dengan model server seperti Java/Tomcat dan Python/WSGI tertentu.

Thread lebih ringan dari process tetapi tetap memiliki biaya.

---

## 28. Event Loop

```mermaid
flowchart TD
    E["Single Event Loop"] --> Q["Event / Task Queue"]
    E --> IO["Nonblocking I/O"]
    IO --> Q
    Q --> E
```

Contoh pada materi:
- Node.js,
- nginx.

Model ini bergantung pada asynchronous/non-blocking I/O.

---

## 29. Goroutine M:N

```mermaid
flowchart TD
    G["Banyak Goroutine"] --> R["Go Runtime Scheduler"]
    R --> T1["OS Thread 1"]
    R --> T2["OS Thread 2"]
    R --> T3["OS Thread 3"]
```

Goroutine memberikan abstraction concurrency yang lebih ringan dan diatur runtime.

---

## 30. Perbandingan

| Model | Unit utama |
|---|---|
| Process-per-request | Process |
| Thread-per-request | OS thread |
| Event loop | Event + async operation |
| Go | Goroutine di atas OS thread |

Tidak ada satu model yang selalu terbaik; masing-masing memiliki trade-off.

---

# BAGIAN K — MINIMAL GO WEB SERVER

## 31. Program Dasar

Materi memberikan server minimal:

```go
package main

import (
    "fmt"
    "log"
    "net/http"
)

func main() {
    http.HandleFunc(
        "/",
        func(
            w http.ResponseWriter,
            r *http.Request,
        ) {
            fmt.Fprint(
                w,
                "Hello, World!",
            )
        },
    )

    http.HandleFunc(
        "/products",
        func(
            w http.ResponseWriter,
            r *http.Request,
        ) {
            fmt.Fprint(
                w,
                "Product list",
            )
        },
    )

    log.Println(
        "Server starting on :8080",
    )

    log.Fatal(
        http.ListenAndServe(
            ":8080",
            nil,
        ),
    )
}
```

---

## 32. `http.HandleFunc`

```go
http.HandleFunc(
    "/products",
    handler,
)
```

Mendaftarkan route dan handler.

Konsep:

```text
GET /products
      ↓
handler function
```

---

## 33. `http.ResponseWriter`

```go
w http.ResponseWriter
```

Digunakan untuk menulis response.

Contoh:

```go
fmt.Fprint(
    w,
    "Hello"
)
```

---

## 34. `*http.Request`

```go
r *http.Request
```

Merepresentasikan HTTP request.

Di dalamnya terdapat informasi seperti:
- method,
- URL,
- header,
- body.

---

## 35. `ListenAndServe`

```go
http.ListenAndServe(
    ":8080",
    nil,
)
```

Menjalankan HTTP server pada port `8080`.

Dengan `nil`, contoh memakai default ServeMux.

---

# 36. Hubungan Seluruh Materi

```mermaid
flowchart LR
    C["Client HTTP Request"] --> S["Go net/http"]
    S --> H["Handler"]
    H --> BL["Business Logic"]
    BL --> DB[("Database / External Service")]
    DB --> BL
    BL --> RW["ResponseWriter"]
    RW --> C
```

---

# 37. Yang Perlu Diingat untuk UTS

> [!important]
> 1. Alasan memilih Go.
> 2. Compiled.
> 3. Static typing.
> 4. Simplicity.
> 5. Explicit error handling.
> 6. `gofmt`.
> 7. Goroutine.
> 8. Standard library.
> 9. `net/http`.
> 10. Trade-off ecosystem.
> 11. Framework Go.
> 12. Kapan Go cocok.
> 13. Model M:N.
> 14. Blocking I/O dan goroutine lain.
> 15. Process vs thread vs event loop vs goroutine.
> 16. `HandleFunc`.
> 17. `ResponseWriter`.
> 18. `*http.Request`.
> 19. `ListenAndServe`.

## Mini Latihan

1. Mengapa goroutine cocok untuk web server?
2. Apa perbedaan goroutine dengan OS thread secara konsep?
3. Apa fungsi `net/http`?
4. Apa trade-off explicit error handling?
5. Apa perbedaan execution model event loop dan goroutine M:N?
