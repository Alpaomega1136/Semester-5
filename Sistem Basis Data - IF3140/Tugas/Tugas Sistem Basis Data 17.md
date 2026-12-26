![[Screenshot 2026-11-06 073056.png]]

## a. User A hanya dapat membaca ketiga tabel

Jawaban:

```
GRANT SELECT ON Instruktur TO A;
GRANT SELECT ON Pelajaran TO A;
GRANT SELECT ON Pengajaran TO A;
```

Penjelasan:

`GRANT SELECT` memberikan hak membaca data tanpa memberikan hak untuk menambah (`INSERT`), mengubah (`UPDATE`), atau menghapus (`DELETE`) data.

Dengan demikian, User A hanya memiliki hak baca pada ketiga tabel.

## b. User B dan C sebagai instruktur kepala

Jawaban:

```
GRANT INSERT, UPDATE, DELETE
ON Instruktur
TO B, C
WITH GRANT OPTION;
```

Penjelasan:

- `INSERT`: Menambahkan data instruktur.
    
- `UPDATE`: Mengubah data instruktur.
    
- `DELETE`: Menghapus data instruktur.
    
- `WITH GRANT OPTION`: Memungkinkan B dan C memberikan hak akses tersebut kepada pengguna lain.
    

Hak ini hanya berlaku pada tabel `Instruktur`.

## c. User D hanya dapat membaca Pengajaran untuk IDInstruktur = 12345 dan Tahun = 2014

Jawaban:

```
CREATE VIEW Pengajaran_D AS
SELECT *
FROM Pengajaran
WHERE IDInstruktur = 12345
  AND Tahun = 2014;

GRANT SELECT ON Pengajaran_D TO D;
```

Penjelasan:

`CREATE VIEW` digunakan untuk membatasi data yang dapat dibaca oleh User D berdasarkan dua kondisi:

- `IDInstruktur = 12345`
    
- `Tahun = 2014`
    

User D hanya diberikan hak `SELECT` pada view `Pengajaran_D`, bukan pada tabel `Pengajaran` secara langsung.

## d. Mencabut hak baca User A pada tabel Pengajaran

Jawaban:

```
REVOKE SELECT
ON Pengajaran
FROM A;
```

Penjelasan:

`REVOKE SELECT` mencabut hak membaca User A pada tabel `Pengajaran`.

User A tetap memiliki hak `SELECT` pada tabel `Instruktur` dan `Pelajaran` karena kedua hak tersebut tidak dicabut.

## e. Mencabut seluruh hak User B pada tabel Instruktur, termasuk hak yang diteruskan

Jawaban:

```
REVOKE ALL PRIVILEGES
ON Instruktur
FROM B
CASCADE;
```

Penjelasan:

- `REVOKE ALL PRIVILEGES`: Mencabut seluruh privilege User B pada tabel `Instruktur`, termasuk grant option yang dimilikinya.
    
- `CASCADE`: Mencabut hak akses turunan yang bergantung pada pemberian privilege dari B.
    

Misalnya, sebelumnya B memberikan hak kepada User E:

```
GRANT INSERT ON Instruktur TO E;
```

Ketika hak B dicabut menggunakan `CASCADE`, hak `INSERT` milik E yang bergantung pada B juga dicabut.

Namun, jika E memiliki hak yang sama dari pengguna lain melalui jalur pemberian yang masih valid, E dapat tetap mempertahankan hak tersebut.

## Ringkasan Jawaban

|No.|Kebutuhan|Perintah SQL|
|---|---|---|
|a|A hanya dapat membaca ketiga tabel|`GRANT SELECT`|
|b|B dan C dapat INSERT, UPDATE, DELETE serta meneruskan hak|`GRANT ... WITH GRANT OPTION`|
|c|D hanya membaca pengajaran tertentu|`CREATE VIEW` dan `GRANT SELECT`|
|d|Cabut hak membaca Pengajaran dari A|`REVOKE SELECT`|
|e|Cabut seluruh hak B beserta hak turunannya|`REVOKE ALL PRIVILEGES ... CASCADE`|

### Perbedaan penting: CASCADE dan RESTRICT

|Perintah|Fungsi|
|---|---|
|`REVOKE ... CASCADE`|Mencabut privilege dan privilege turunan yang bergantung padanya.|
|`REVOKE ... RESTRICT`|Menolak pencabutan apabila masih terdapat privilege turunan yang bergantung padanya.|

Kesimpulan: Jawaban (e) harus menggunakan `CASCADE`, bukan `RESTRICT`, karena soal secara eksplisit meminta agar hak yang pernah diteruskan oleh User B juga dicabut.