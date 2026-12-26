
---

# IF3110 — JavaScript

> [!abstract] Gambaran Materi
> JavaScript digunakan untuk menambahkan **logic dan interactivity** pada halaman web. Materi membahas JavaScript Engine, variable dan typing, function/closure, array/object, DOM dan event, memory management, runtime model, asynchronous JavaScript, Promise, async/await, hingga TypeScript.

---

# BAGIAN A — PENGENALAN JAVASCRIPT

## 1. Karakteristik JavaScript

Materi menekankan bahwa:
- syntax JavaScript mirip Java, tetapi **JavaScript bukan Java**,
- object dapat menjadi general container,
- function merupakan **first-class value**,
- closure merupakan konsep penting,
- JavaScript menggunakan prototype sebagai dasar object inheritance,
- keyword `class` dipandang sebagai syntax di atas prototype,
- JavaScript distandardisasi sebagai **ECMAScript**.

Secara umum, JavaScript dapat dijalankan di browser dan juga pada environment server tertentu.

---

## 2. JavaScript Engine

JavaScript Engine adalah program yang mengeksekusi JavaScript code.

Contoh pada materi:
- **V8**
- **JavaScriptCore**

Materi menjelaskan bahwa browser memiliki engine untuk menjalankan JavaScript.

> [!important]
> DOM bukan bagian dari JavaScript Engine. DOM disediakan oleh browser sebagai bagian environment yang dapat digunakan script.

---

## 3. HTML + CSS + JavaScript

HTML dan CSS tidak cukup untuk dynamic logic yang kompleks.

Hubungan sederhananya:

```text
HTML       -> structure
CSS        -> presentation
JavaScript -> logic & interaction
```

Dengan JavaScript, halaman dapat:
- merespons click,
- mengubah isi halaman,
- menjalankan logic,
- membaca input user,
- melakukan request ke server.

---

## 4. Menempatkan JavaScript di HTML

### Internal Script

```html
<script>
  console.log("Hello");
</script>
```

### External Script

```html
<script src="app.js"></script>
```

Materi juga menyebut bahwa script dapat diletakkan pada file `.js` tersendiri.

Browser kemudian mengeksekusi code tersebut dengan JavaScript Engine.

---

# BAGIAN B — VARIABLE DAN DATA TYPE

## 5. Variable dan Scope

Materi membahas:
- global scope,
- local scope.

Contoh:

```javascript
var score = 90;
```

Variable yang dibuat di dalam function dengan `var` memiliki local/function scope.

Materi juga mengingatkan bahwa variable tanpa declaration dapat menjadi global pada pola JavaScript lama.

---

## 6. Hoisting

Hoisting adalah mekanisme ketika declaration function/variable diproses sebelum statement tertentu dijalankan.

Contoh:

```javascript
console.log(x);
var x = 10;
```

Secara konseptual:

```javascript
var x;
console.log(x);
x = 10;
```

Karena assignment belum terjadi, nilai awal yang terlihat adalah `undefined`.

Materi menyarankan penggunaan `let` untuk mengurangi perilaku membingungkan yang sering muncul dari `var`.

---

## 7. Data Type

Materi membahas beberapa type:
- Number,
- String,
- Boolean,
- Object,
- Function,
- Array,
- Null,
- Undefined.

Contoh:

```javascript
let age = 20;
let name = "Raymond";
let active = true;
```

JavaScript tidak mengharuskan programmer menuliskan type variable di awal.

---

## 8. Truthy dan Falsy

Materi menyebut value falsy seperti:
- `0`,
- `false`,
- `null`,
- `undefined`,
- `""`,
- `NaN`.

Value selain falsy akan dianggap truthy dalam boolean context.

Contoh:

```javascript
if ("hello") {
  console.log("truthy");
}
```

---

## 9. `undefined` dan `null`

Materi menekankan bahwa `undefined` dan `null` berbeda.

```javascript
typeof undefined;
// "undefined"
```

Sedangkan:

```javascript
typeof null;
// "object"
```

`undefined` dapat muncul pada variable atau property yang belum memiliki value, sedangkan `null` adalah value khusus untuk menyatakan tidak ada value.

---

## 10. Loosely Typed

JavaScript disebut loosely typed karena conversion type dapat terjadi secara otomatis.

Contoh:

```javascript
10 + " objects"
```

menghasilkan string:

```text
"10 objects"
```

---

## 11. Dynamically Typed

JavaScript juga dynamically typed.

```javascript
let x = 10;
x = "ten";
```

Type dari `x` dapat berubah berdasarkan value yang disimpan.

Type tidak harus ditentukan saat declaration dan tidak diperiksa secara statis seperti pada statically typed language.

---

## 12. Type Conversion

Conversion dapat dilakukan saat operasi.

Contoh materi:

```javascript
10 + " objects"
// "10 objects"
```

JavaScript menyesuaikan type agar operasi dapat dilakukan.

---

## 13. Type Coercion

Operator tertentu dapat melakukan coercion.

```javascript
"5" == 5
// true
```

Strict equality:

```javascript
"5" === 5
// false
```

Materi menyarankan:
- `===`
- `!==`

karena tidak melakukan type coercion seperti `==` dan `!=`.

---

# BAGIAN C — CONTROL FLOW DAN ITERATION

## 14. Iterasi Array

Contoh:

```javascript
for (
  var i = 0;
  i < array.length;
  i += 1
) {
  console.log(array[i]);
}
```

Loop berjalan berdasarkan index array.

---

## 15. Iterasi Object

Materi memberi pola:

```javascript
for (
  var name in object
) {
  if (
    object.hasOwnProperty(name)
  ) {
    console.log(
      object[name]
    );
  }
}
```

`for...in` digunakan untuk mengakses property object.

---

## 16. Exception Handling

JavaScript dapat menghasilkan error seperti `TypeError`.

Penanganan error dapat dilakukan dengan:

```javascript
try {
  riskyOperation();
} catch (err) {
  console.error(err);
}
```

Program juga dapat melempar error menggunakan `throw`.

Tujuan exception handling adalah mengelola error tanpa membiarkan seluruh alur program gagal tanpa kontrol.

---

# BAGIAN D — FUNCTION

## 17. Function

Function mengelompokkan logic yang dapat digunakan kembali.

```javascript
function multiply(
  x,
  y
) {
  return x * y;
}
```

Function juga dapat didefinisikan di dalam function lain.

---

## 18. Bentuk Function

### Function Declaration

```javascript
function f(x, y) {
  return x * y;
}
```

### Function Expression

```javascript
var f =
  function (x, y) {
    return x * y;
  };
```

### Function Constructor

```javascript
var f =
  new Function(
    "x",
    "y",
    "return x*y;"
  );
```

### Arrow Function

```javascript
const f =
  (x, y) => x * y;
```

Materi menunjukkan JavaScript memiliki beberapa cara membuat function.

---

## 19. Function sebagai First-Class Value

Function dapat diperlakukan sebagai data.

```javascript
function square(x) {
  return x * x;
}

var operation = square;

console.log(
  operation(5)
);
```

Function dapat:
- disimpan pada variable,
- dikirim sebagai argument,
- dikembalikan oleh function lain.

Konsep ini menjadi dasar callback.

---

## 20. Function Argument

JavaScript memiliki perilaku argument yang fleksibel.

Materi membahas object `arguments`:

```javascript
function show() {
  console.log(
    arguments[0]
  );
}
```

Argument checking dilakukan pada runtime, bukan compile-time.

---

# BAGIAN E — CLOSURE

## 21. Apa itu Closure?

Materi mendefinisikan closure sebagai kombinasi function dengan reference terhadap surrounding lexical environment.

Contoh:

```javascript
function createCounter() {
  let count = 0;

  return function () {
    count++;
    return count;
  };
}

const counter =
  createCounter();
```

Ketika:

```javascript
counter();
counter();
```

inner function masih dapat mengakses `count`.

---

## 22. Mengapa Closure Penting?

Closure memungkinkan function mempertahankan akses ke state yang ada ketika function dibuat.

Digunakan dalam:
- callback,
- event handling,
- function factory,
- state encapsulation.

```mermaid
flowchart TD
    O["Outer function"] --> V["Lexical variable: count"]
    O --> I["Inner function"]
    I -->|"Closure: tetap memiliki akses"| V
    I --> C["Pemanggilan berikutnya"]
```

---

# BAGIAN F — ARRAY

## 23. Membuat Array

Dengan constructor:

```javascript
var a =
  new Array(
    1,
    2,
    3
  );
```

Dengan literal:

```javascript
var a = [
  1,
  2,
  3
];
```

Akses:

```javascript
a[0];
```

---

## 24. Method Array

Materi membahas operasi seperti:
- convert ke string,
- reverse,
- sort,
- join,
- slice,
- splice.

Contoh:

```javascript
a.join(", ");
a.reverse();
a.sort();
```

`slice()` digunakan untuk mengambil bagian, sedangkan `splice()` dapat menghapus atau menambah element.

---

# BAGIAN G — OBJECT DAN PROTOTYPE

## 25. Object

Object dapat dibuat dengan constructor:

```javascript
var book =
  new Object();

book.title =
  "JavaScript";
```

atau literal:

```javascript
var book = {
  title: "JavaScript",
  year: 2026
};
```

---

## 26. Mengakses Property

Dot notation:

```javascript
book.title
```

Associative-style notation:

```javascript
book["title"]
```

Property dapat diiterasi atau dihapus.

---

## 27. Prototype-Based Object

JavaScript menggunakan prototype sebagai dasar inheritance.

```text
Object
  |
prototype
  |
parent behavior
```

Materi menekankan bahwa `class` pada JavaScript merupakan syntax yang tetap berkaitan dengan prototype.

---

# BAGIAN H — BROWSER OBJECT DAN DOM

## 28. Browser Object

Materi memperkenalkan object browser seperti:
- `window`,
- `document`,
- object browser lain.

### `window`
Global execution context pada browser.

### `document`
Page yang sedang dirender.

---

## 29. DOM

**Document Object Model** merepresentasikan struktur HTML sebagai tree object di memory browser.

HTML:

```html
<h1 id="demo">
  Old
</h1>
```

JavaScript:

```javascript
var title =
  document.getElementById(
    "demo"
  );

title.innerHTML =
  "Hello World";
```

Dengan DOM, script dapat:
- mencari element,
- mengubah content,
- membuat element,
- membaca/mengubah property.

---

# BAGIAN I — EVENT

## 30. Event Handler

Event handler adalah function yang dijalankan ketika event tertentu terjadi.

Contoh event:
- click,
- change,
- mouse event,
- load.

```javascript
button.addEventListener(
  "click",
  function (event) {
    console.log("clicked");
  }
);
```

Event object dikirim ke handler.

---

## 31. `onclick` vs `addEventListener`

Materi membahas dua pendekatan:

### `onclick`
Sederhana, tetapi terbatas untuk satu handler property.

### `addEventListener`
Lebih fleksibel dan dapat memasang beberapa listener.

```javascript
element.addEventListener(
  "click",
  handler
);
```

Listener dapat dilepas menggunakan `removeEventListener`.

---

## 32. Event Propagation

Event bergerak melalui beberapa fase:

```mermaid
flowchart TD
    A["Ancestor"] -->|"Capturing"| B["Parent"]
    B -->|"Capturing"| C["Target"]
    C -->|"Bubbling"| D["Parent listener"]
    D -->|"Bubbling"| E["Ancestor listener"]
```

Tiga konsep:
1. capturing,
2. target,
3. bubbling.

Memahami propagation penting karena event child dapat memengaruhi handler di ancestor.

---

# BAGIAN J — MEMORY MANAGEMENT

## 33. Memory Lifecycle

Secara umum:
1. allocate,
2. use,
3. release.

JavaScript menggunakan garbage collection.

Programmer tidak membebaskan object secara manual, tetapi perlu memastikan tidak mempertahankan reference yang tidak diperlukan.

---

## 34. Reference dan Garbage Collection

Variable dapat menyimpan reference menuju object.

```javascript
const user = {
  name: "Raymond"
};
```

Selama object masih reachable melalui reference, object dianggap masih dibutuhkan.

Jika tidak reachable lagi, garbage collector dapat membersihkannya.

---

## 35. Memory Leak

Memory leak terjadi ketika object yang sudah tidak dibutuhkan masih memiliki reference.

Penyebab dapat berupa:
- event listener yang tidak dilepas,
- timer terus aktif,
- global structure terus membesar,
- closure mempertahankan data besar.

Akibatnya penggunaan memory dapat meningkat terus.

---

# BAGIAN K — JAVASCRIPT RUNTIME MODEL

## 36. Call Stack

Call stack menyimpan function execution frame.

```javascript
function a() {
  b();
}

function b() {
  console.log("B");
}

a();
```

Konsep:

```mermaid
flowchart TD
    A["Call Stack"] --> B["a()"]
    B --> C["b()"]
    C --> D["console.log()"]
    D -.->|"Return"| C
```

Function di atas stack selesai terlebih dahulu.

---

## 37. Heap

Heap adalah area memory tempat object dialokasikan.

```javascript
const obj = {
  value: 10
};
```

Variable menyimpan reference menuju data pada heap.

---

## 38. Queue

Task/callback yang siap dijalankan menunggu dalam queue.

```text
Task ready
   ↓
Queue
```

Callback baru dapat dieksekusi ketika runtime dapat memindahkannya ke call stack.

---

## 39. Event Loop

Event loop mengatur hubungan queue dan call stack.

```mermaid
flowchart LR
    W["Browser / Web APIs"] -->|"Callback siap"| Q["Task Queue"]
    Q --> EL["Event Loop"]
    EL -->|"Saat stack siap"| CS["Call Stack"]
    CS -->|"Memulai operasi async"| W
```

Ketika call stack dapat menerima pekerjaan baru, event loop menjadwalkan task berikutnya.

---

## 40. Single-Threaded Execution

JavaScript utama dijalankan sequential pada execution thread utama.

Jika synchronous task berjalan terlalu lama:

```javascript
while (true) {
}
```

UI dapat terblokir.

Karena itu asynchronous programming penting dalam aplikasi browser.

---

# BAGIAN L — ASYNCHRONOUS JAVASCRIPT

## 41. Callback

Callback adalah function yang diberikan agar dijalankan setelah event/operation tertentu.

```javascript
setTimeout(
  function () {
    console.log("done");
  },
  1000
);
```

Jika callback bertumpuk terlalu banyak, code dapat sulit dibaca.

---

## 42. Promise

Promise merepresentasikan hasil asynchronous yang akan selesai atau gagal di masa depan.

State:
- pending,
- fulfilled,
- rejected.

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
  )
  .catch(
    error =>
      console.error(error)
  );
```

---

## 43. Promise Chaining

`then()` mengembalikan Promise sehingga beberapa operasi dapat dirangkai.

```mermaid
flowchart LR
    A["Promise A"] -->|"then"| B["Promise B"]
    B -->|"then"| C["Promise C"]
    A -.->|"rejected"| E["catch: error handler"]
    B -.->|"rejected"| E
```

Ini memudahkan sequential asynchronous workflow.

---

## 44. Async/Await

`async` membuat function bekerja dengan Promise.

```javascript
async function loadData() {
  const response =
    await fetch(
      "/api/data"
    );

  const data =
    await response.json();

  return data;
}
```

`await` menunggu Promise di dalam async function dengan syntax yang lebih linear.

---

# BAGIAN M — TYPESCRIPT

## 45. Apa itu TypeScript?

Materi menjelaskan TypeScript sebagai:
- bahasa yang mencakup JavaScript syntax,
- memiliki syntax tambahan untuk type,
- menyediakan type checker,
- compiler/transpiler,
- language service.

Contoh:

```typescript
function add(
  a: number,
  b: number
): number {
  return a + b;
}
```

---

## 46. JavaScript vs TypeScript

| JavaScript | TypeScript |
|---|---|
| Dynamic typing | Menambahkan static type checking |
| Banyak issue type terlihat saat runtime | Banyak issue dapat dideteksi lebih awal |
| Dijalankan JS engine | Ditansformasikan menjadi JavaScript |

TypeScript tidak menggantikan JavaScript runtime; output akhirnya tetap JavaScript.

---

# 47. Hubungan Seluruh Materi

```mermaid
flowchart TD
    S["JavaScript Source"] --> E["JavaScript Engine"]
    E --> CS["Call Stack"]
    E --> H[("Heap")]
    CS --> API["Browser APIs / async operations"]
    API --> Q["Queue"]
    Q --> EL["Event Loop"]
    EL --> CS
    E --> DOM["DOM API: halaman web"]
```

---

# 48. Yang Perlu Diingat untuk UTS

> [!important]
> 1. JavaScript bukan Java.
> 2. JavaScript Engine vs DOM.
> 3. Variable dan scope.
> 4. Hoisting.
> 5. Data type.
> 6. Truthy/falsy.
> 7. `undefined` vs `null`.
> 8. Loosely dan dynamically typed.
> 9. Conversion dan coercion.
> 10. `==` vs `===`.
> 11. Function sebagai first-class value.
> 12. Closure.
> 13. Array dan method.
> 14. Object dan prototype.
> 15. DOM.
> 16. Event handler.
> 17. Event propagation.
> 18. Memory lifecycle dan memory leak.
> 19. Call stack, heap, queue.
> 20. Event loop.
> 21. Callback.
> 22. Promise.
> 23. Async/await.
> 24. TypeScript.

## Mini Latihan

1. Mengapa JavaScript disebut dynamically typed?
2. Apa perbedaan `==` dan `===`?
3. Apa arti function sebagai first-class value?
4. Apa yang dipertahankan sebuah closure?
5. Apa perbedaan JavaScript Engine dan DOM?
6. Jelaskan hubungan call stack, queue, dan event loop.
