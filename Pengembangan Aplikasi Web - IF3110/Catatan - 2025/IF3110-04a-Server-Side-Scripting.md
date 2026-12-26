
# IF3110 — Server-Side Scripting

> [!abstract] Gambaran Materi
> Server-side scripting adalah pemrosesan aplikasi web yang dilakukan di sisi server. Server membaca request context, melakukan routing, memproses form, menjalankan logic, mengakses file/database, lalu menghasilkan response. Materi juga membahas PHP cukup mendalam sebagai contoh bahasa server-side.

---

# BAGIAN A — WEB STACK DAN SERVER-SIDE

## 1. Web Stack

Web stack adalah kumpulan software yang diperlukan untuk mengembangkan dan menjalankan aplikasi web.

Materi mencakup komponen seperti:
- Operating System,
- Web Server,
- Programming Language,
- Web Framework,
- Database Server.

Contoh stack:

### MEAN / MERN / MEVN

```text
MongoDB
Express
Angular / React / Vue
Node.js
```

### LAMP

```text
Linux
Apache
MySQL/MariaDB
PHP
```

### XAMPP

```text
Cross-platform
Apache
MySQL/MariaDB
PHP / Perl
```

Materi juga menampilkan stack berbasis Go.

> [!important]
> Web stack berbeda dengan web framework. Framework hanya salah satu bagian stack.

---

## 2. Server-Side Languages

Contoh yang dibahas:
- PHP,
- JavaScript/TypeScript,
- Python,
- Ruby,
- Java,
- C#,
- Scala,
- Go.

Framework dapat membantu berbagai tugas, tetapi tanggung jawab backend pada dasarnya tetap mirip:
- menerima request,
- routing,
- processing,
- data access,
- response generation.

---

## 3. Aspek Server-Side

Materi menyoroti empat aspek utama:
1. **Routing**
2. **Templating**
3. **Form Processing**
4. **Data Access**

Keempatnya menggambarkan pekerjaan inti aplikasi server-side.

---

# BAGIAN B — REQUEST PROCESSING

## 4. Request Context

Browser mengirim request melalui HTTP.

Informasi yang tersedia bagi server disebut request context, misalnya:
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

Backend membaca context tersebut untuk memutuskan logic yang harus dijalankan.

---

## 5. Routing

Routing memetakan URL tertentu ke function/handler.

```mermaid
flowchart LR
    R["GET /products"] --> RT["Router"]
    RT --> H["productsHandler()"]
    H --> O["Response HTML / JSON"]
```

Materi menampilkan syntax URI:

```text
scheme:[//authority]path[?query][#fragment]
```

Contoh:

```text
https://myweb.app/view
```

Routing memungkinkan URL tidak sekadar berarti nama file, tetapi dapat menjadi identifier sebuah operation/application handler.

---

## 6. Tanpa Routing vs Dengan Routing

### Tanpa Application Routing

```mermaid
flowchart LR
    B["Browser"] --> W["Web Server"]
    W --> F["File statis: about.html"]
    F --> B
```

Server hanya mengembalikan file.

### Dengan Application Routing

```mermaid
flowchart TD
    R["GET /profile"] --> ROUTE["Application Router"]
    ROUTE --> HANDLER["profileHandler()"]
    HANDLER --> RESP["HTML / JSON response"]
```

Dengan web application, response dapat dihasilkan secara dinamis.

---

# BAGIAN C — TEMPLATING

## 7. Apa itu Template?

Template adalah file yang berisi:
- static data,
- placeholder untuk dynamic data.

Contoh konsep:

```html
<h1>{{ .Title }}</h1>
<p>
  Welcome, {{ .Username }}
</p>
```

Data:

```text
Title = Dashboard
Username = Raymond
```

Hasil:

```html
<h1>Dashboard</h1>
<p>Welcome, Raymond</p>
```

Template memisahkan presentation dari data/logic.

---

## 8. Base Template dan Child Template

Materi menunjukkan pola template seperti:
- `templates/base.html`,
- `templates/home.html`.

Secara konsep:

```mermaid
flowchart TD
    BASE["base.html: layout umum"] --> HEADER["Header"]
    BASE --> CONTENT["Content slot"]
    BASE --> FOOTER["Footer"]
    HOME["home.html"] -->|"Mengisi content"| CONTENT
```

Layout umum dapat digunakan kembali untuk banyak page.

---

# BAGIAN D — FORM PROCESSING

## 9. Form POST

Materi menyebut POST form biasanya diproses oleh server-side program.

HTML:

```html
<form
  action="/login"
  method="post"
>
  <input
    name="username"
  >

  <input
    name="password"
    type="password"
  >

  <button>
    Login
  </button>
</form>
```

Server menerima value form dan menjalankan logic lebih lanjut.

---

## 10. Alur Form Processing

```mermaid
flowchart TD
    U["User mengisi form"] --> R["POST Request"]
    R --> RT["Server Routing"]
    RT --> READ["Read Form Values"]
    READ --> VAL{"Valid?"}
    VAL -->|"Tidak"| ERR["Error response"]
    VAL -->|"Ya"| ACT["Process / Data Access"]
    ACT --> RESP["Success response"]
```

Response dapat berupa:
- halaman berhasil,
- error,
- redirect,
- JSON.

---

# BAGIAN E — PHP

## 11. Apa itu PHP?

PHP adalah server-side scripting language yang dapat di-embed dalam HTML.

Contoh:

```php
<?php
echo "Hello World";
?>
```

Yang membedakan PHP dengan client-side JavaScript adalah lokasi eksekusinya.

```mermaid
flowchart LR
    B["Browser"] -->|"HTTP Request"| S["Web Server"]
    S --> P["PHP Runtime"]
    P -->|"Generated HTML / JSON"| S
    S -->|"HTTP Response"| B
```

Browser menerima hasil, bukan menjalankan source PHP server.

---

## 12. Perkembangan PHP

Materi membahas perkembangan:
- PHP/FI,
- PHP 3,
- PHP 5,
- PHP 6 eksperimental,
- PHP 7,
- PHP 8.

Hal pentingnya adalah PHP berkembang dari scripting web menjadi bahasa yang mendukung:
- OOP,
- typing yang semakin baik,
- error handling,
- performance improvement.

---

## 13. Apa yang Bisa Dilakukan PHP?

Materi menjelaskan PHP dapat:
- mengumpulkan form data,
- menghasilkan dynamic page,
- mengirim/menerima cookie,
- mengakses file,
- mengakses database,
- menghasilkan output selain HTML.

Jadi PHP bukan hanya "mencetak HTML".

---

# BAGIAN F — SYNTAX DASAR PHP

## 14. PHP Tag

Contoh:

```php
<?php
$nama = "amir";
?>
```

Materi juga menampilkan short form tertentu.

Statement umumnya diakhiri:

```text
;
```

---

## 15. Comment

PHP mendukung beberapa bentuk comment:

```php
// comment
```

```php
# comment
```

```php
/*
multi-line
comment
*/
```

---

## 16. Variable

Variable PHP diawali `$`.

```php
$name = "Raymond";
$age = 20;
```

PHP tidak mengharuskan explicit type pada declaration variable.

---

# BAGIAN G — DATA TYPE

## 17. Scalar Type

Materi menyebut:
- boolean,
- integer,
- float/double,
- string.

Contoh:

```php
$active = true;
$age = 20;
$gpa = 3.8;
$name = "Raymond";
```

---

## 18. Compound Type

Compound type:
- array,
- object.

Array menyimpan collection/map.
Object menyimpan instance dari class/object model.

---

## 19. Special Type

Materi membahas:
- resource,
- NULL.

Resource mengacu pada external resource seperti file/database connection.
NULL menunjukkan tidak adanya value.

---

## 20. Pseudo-Type

Materi menyebut pseudo-type seperti:
- `mixed`,
- `number`,
- `callback`,
- `void`.

Konsep ini membantu mendeskripsikan jenis value yang diterima/dikembalikan function.

---

# BAGIAN H — PHP ARRAY

## 21. Array sebagai Ordered Map

Salah satu poin penting:

> PHP array sebenarnya merupakan **ordered map**.

Artinya array PHP dapat digunakan seperti:
- indexed array,
- associative array,
- dictionary,
- list,
- stack,
- queue.

---

## 22. Indexed Array

```php
$buah = array(
  "apel",
  "mangga",
  "jambu"
);
```

Akses:

```php
echo $buah[0];
```

---

## 23. Menambah Item

```php
$buah[] = "jeruk";
```

PHP otomatis menambahkan index berikutnya.

---

## 24. Menghitung Panjang

```php
$len =
  count($buah);
```

---

## 25. Associative Array

```php
$pengguna = array(
  "nama" => "amir",
  "alamat" => "ganesha 10"
);
```

Akses:

```php
echo
  $pengguna["nama"];
```

---

## 26. Multidimensional Array

Array dapat berisi array lain.

```php
$cities = array(
  "Jawa Barat" => array(
    "Bandung",
    "Cianjur"
  ),
  "Jawa Tengah" => array(
    "Semarang",
    "Magelang"
  )
);
```

Akses:

```php
$cities[
  "Jawa Barat"
][0];
```

---

## 27. Iterasi Array

Indexed:

```php
for (
  $i = 0;
  $i < count($buah);
  $i++
) {
  echo $buah[$i];
}
```

Associative:

```php
foreach (
  $pengguna
  as $key => $value
) {
  echo
    "$key: $value";
}
```

---

# BAGIAN I — FUNCTION

## 28. Definisi Function

```php
function add(
  $a,
  $b
) {
  return $a + $b;
}
```

Pemanggilan:

```php
$result =
  add(2, 3);
```

---

## 29. Parameter by Reference

```php
function stripCommas(
  &$text
) {
  $text =
    str_replace(
      ",",
      "",
      $text
    );
}
```

Pemanggilan:

```php
$number =
  "10,000";

stripCommas(
  $number
);
```

Karena parameter diberi `&`, perubahan dapat memengaruhi variable caller.

---

## 30. Variable Scope

Variable di dalam function secara default local.

Untuk memakai global:

```php
global $name;
```

Konsep:

```text
Global Scope
   |
function
   |
needs "global"
to access variable
```

---

## 31. Static Variable

Materi menjelaskan static variable dalam function dapat menyimpan state antar-pemanggilan function.

Konsep:

```text
Call 1 -> value berubah
Call 2 -> menggunakan value sebelumnya
```

Berbeda dari local variable biasa yang dibuat ulang setiap call.

---

## 32. Dynamic Function Call

Function name dapat disimpan pada variable.

```php
function write($text) {
  echo $text;
}

$myFunction =
  "write";

$myFunction(
  "Hello"
);
```

Function yang dieksekusi ditentukan secara dynamic dari variable.

---

# BAGIAN J — OBJECT

## 33. Object Model

Materi menjelaskan PHP memiliki object model yang mendukung:
- visibility,
- abstract/final class,
- abstract/final method,
- interface,
- cloning,
- type hinting.

Contoh sederhana:

```php
class Student {
  public $name;

  public function greet() {
    return
      "Hello " .
      $this->name;
  }
}
```

---

## 34. Object Reference

Materi menjelaskan variable object berisi reference/handle ke object.

Konsep:

```text
Variable
   |
reference
   |
Object
```

Jadi assignment object tidak dipandang sekadar menyalin seluruh isi object secara mentah.

---

# BAGIAN K — RESOURCE DAN NULL

## 35. Resource

Resource adalah variable khusus yang memegang reference ke external resource.

Contoh:
- opened file,
- database connection,
- image canvas.

```text
PHP Variable
     |
resource handle
     |
External Resource
```

Resource biasanya dibuat dan digunakan melalui function khusus.

---

## 36. NULL

`NULL` berarti variable tidak memiliki value.

Variable dapat dianggap null jika:
- diberi constant `NULL`,
- belum diberi value,
- telah di-`unset()`.

Contoh:

```php
$value = NULL;
```

---

# BAGIAN L — TYPE JUGGLING

## 37. Apa itu Type Juggling?

PHP menentukan type variable berdasarkan context/value.

```php
$var = "hello";
```

`$var` menjadi string.

Kemudian:

```php
$var = 10;
```

menjadi integer.

PHP dapat melakukan conversion otomatis pada operasi tertentu.

---

# BAGIAN M — VARIABLE LANJUTAN

## 38. Variable Scope

Materi menegaskan:
- default local scope di function,
- `global` untuk global variable,
- mendukung static variable.

---

## 39. Variable of Variable

PHP dapat membuat variable berdasarkan value variable lain.

```php
$a = "hello";
$$a = "world";
```

Secara konsep:

```text
$a = "hello"
$$a -> $hello
```

Ini menunjukkan fleksibilitas nama variable pada runtime.

---

# BAGIAN N — PREDEFINED VARIABLES

## 40. Superglobal / Predefined Variables

Materi mencantumkan:

| Variable | Fungsi |
|---|---|
| `$_REQUEST` | Data request |
| `$_GET` | Data GET |
| `$_POST` | Data POST |
| `$_FILES` | File upload |
| `$_SESSION` | Session |
| `$_COOKIE` | Cookie |
| `$_ENV` | Environment |
| `$_SERVER` | Informasi server/request |

Contoh:

```php
$name =
  $_POST["name"];
```

---

# BAGIAN O — INPUT DATA

## 41. Sumber Input

Materi menunjukkan data dapat berasal dari:
- URL/query,
- form,
- cookie,
- session,
- file,
- database.

Contoh query:

```text
/products?id=10
```

PHP:

```php
$id =
  $_GET["id"];
```

---

## 42. Input dari Form

HTML:

```html
<form
  method="post"
  action="submit.php"
>
  <input name="email">
</form>
```

PHP:

```php
$email =
  $_POST["email"];
```

Server membaca value yang dikirim browser.

---

## 43. Input dari Cookie

```php
$theme =
  $_COOKIE["theme"];
```

Cookie dikirim browser pada request sesuai rule cookie.

---

## 44. Input dari Session

Session:

```php
session_start();

$userId =
  $_SESSION["user_id"];
```

Session digunakan untuk mempertahankan context antar-request.

---

# BAGIAN P — OUTPUT

## 45. Jenis Output

Materi menyebut output dapat berupa:
- HTML,
- image,
- file,
- cookie,
- session,
- database operation,
- JSON/XML.

Contoh HTML:

```php
echo
  "<h1>Hello</h1>";
```

Contoh JSON:

```php
echo json_encode(
  array(
    "status" => "ok"
  )
);
```

Server-side code dapat menghasilkan banyak jenis representation.

---

# BAGIAN Q — FILE DAN DATABASE

## 46. File Access

Function yang disebut:
- `fopen()`,
- `fread()`,
- `fwrite()`,
- `fclose()`.

Konsep:

```text
Open file
   ↓
Read / Write
   ↓
Close file
```

Backend perlu menangani error file seperti missing file atau permission.

---

## 47. Database Access

Backend dapat:
1. connect,
2. memilih database,
3. menjalankan query,
4. mengambil hasil.

Konsep:

```mermaid
sequenceDiagram
    participant B as Browser
    participant P as PHP Application
    participant D as Database
    B->>P: HTTP Request
    P->>D: SQL Query
    D-->>P: Rows / result
    P-->>B: HTTP Response
```

Database menyimpan persistent application data.

---

# BAGIAN R — EXECUTION MODEL PHP

## 48. PHP dengan Apache HTTPD

Materi membahas execution model PHP bersama Apache.

Secara konsep:

```text
Browser
  |
HTTP
  v
Apache
  |
PHP execution
  |
Response
```

Web server menerima HTTP, sedangkan PHP menjalankan application code.

---

## 49. PHP dengan NGINX

Materi juga membahas model dengan NGINX.

Konsep:

```text
Browser
  |
NGINX
  |
PHP execution process
  |
PHP Application
```

Artinya web server dan runtime aplikasi dapat menjadi komponen berbeda.

---

# BAGIAN S — PHP 7 DAN PHP 8

## 50. PHP 7

Materi menyoroti:
- performance improvement,
- optional strict typing,
- error/exception handling,
- operator baru.

Contoh null coalescing:

```php
$name =
  $_GET["name"]
  ?? "Guest";
```

Jika `name` tidak tersedia, `"Guest"` digunakan.

---

## 51. PHP 8

Materi menyebut perkembangan seperti:
- syntax baru,
- performance,
- null handling,
- return type,
- asynchronous programming support.

Poin utamanya: PHP modern berkembang jauh dari scripting HTML sederhana.

---

# 52. Hubungan Seluruh Materi

```mermaid
flowchart TD
    R["HTTP Request"] --> C["Request Context"]
    C --> RT["Routing"]
    RT --> A["Server-Side Code"]
    A --> F["Form / Cookie / Session"]
    A --> DB[("Database / File")]
    A --> T["Template or JSON"]
    F --> T
    DB --> T
    T --> RESP["HTTP Response"]
```

---

# 53. Yang Perlu Diingat untuk UTS

> [!important]
> 1. Web stack vs web framework.
> 2. Server-side languages.
> 3. Routing.
> 4. Template.
> 5. Form processing.
> 6. Request context.
> 7. Server-side vs client-side.
> 8. PHP syntax.
> 9. Scalar, compound, special type.
> 10. PHP array sebagai ordered map.
> 11. Indexed vs associative array.
> 12. Function.
> 13. Parameter by reference.
> 14. Scope dan static variable.
> 15. Dynamic function call.
> 16. Object.
> 17. Resource.
> 18. NULL.
> 19. Type juggling.
> 20. Predefined variables.
> 21. Input/output server.
> 22. Cookie/session.
> 23. File access.
> 24. Database access.
> 25. Apache/NGINX dan PHP execution.

## Mini Latihan

1. Apa perbedaan routing dan templating?
2. Mengapa browser tidak menerima source PHP?
3. Mengapa PHP array disebut ordered map?
4. Apa fungsi `$_GET`, `$_POST`, dan `$_SESSION`?
5. Apa efek parameter by reference?
6. Apa perbedaan resource dengan object?
