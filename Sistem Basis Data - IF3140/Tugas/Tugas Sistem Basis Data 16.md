# IF3140 — Latihan Database Security

Materi W11 · Database Security · 10 Soal

## Soal 1 — Ancaman Keamanan Basis Data

Soal:

Deretan kasus kebocoran data pribadi pengguna akhir-akhir ini merupakan salah satu contoh dari jenis ancaman...

Pilihan: Loss of integrity, Loss of availability, Loss of confidentiality, Lost in translation.

Jawaban: Loss of confidentiality.

Penjelasan:

Kebocoran data pribadi termasuk Loss of Confidentiality karena informasi yang bersifat rahasia dapat diakses atau diketahui oleh pihak yang tidak memiliki izin.

Perbedaan ketiga ancaman utama:

- Loss of Integrity: Data diubah tanpa izin.
    
- Loss of Availability: Data atau sistem tidak dapat diakses oleh pihak yang berhak.
    
- Loss of Confidentiality: Informasi rahasia diungkapkan kepada pihak yang tidak berwenang.
    

## Soal 2 — Mekanisme Keamanan Basis Data

Soal:

Berikut merupakan cara-cara yang dapat menjaga keamanan dari basis data, kecuali...

Pilihan: Inference Control, Access Control, Reinforce Doors, Encryption.

Jawaban: Reinforce Doors.

Penjelasan:

Berdasarkan materi, terdapat empat mekanisme utama keamanan basis data:

1. Access Control: Membatasi hak akses pengguna.
    
2. Inference Control: Mencegah pengungkapan data individu melalui analisis statistik.
    
3. Flow Control: Mengatur aliran informasi agar tidak mencapai pihak yang tidak berwenang.
    
4. Encryption: Melindungi informasi dengan mengenkripsi data.
    

Reinforce Doors bukan termasuk empat mekanisme tersebut.

## Soal 3 — Inference Control

Soal:

Melakukan pencegahan pengambilan data individual dapat dilakukan dengan menerapkan...

Pilihan: Inference Control, Access Control, Flow Control, Encryption.

Jawaban: Inference Control.

Penjelasan:

Inference Control mencegah pengguna memperoleh informasi individu melalui hasil query statistik.

Misalnya, pengguna hanya boleh mengetahui rata-rata gaji suatu kelompok, tetapi tidak boleh menyimpulkan gaji seseorang dari kombinasi beberapa query statistik.

## Soal 4 — Audit Trail

Soal:

Log basis data yang mencatat semua operasi yang dilakukan pada basis data sering disebut...

Pilihan: Inference Control, Access Control, Flow Control, Audit Trail.

Jawaban: Audit Trail.

Penjelasan:

Audit Trail merupakan catatan aktivitas yang dilakukan pengguna terhadap basis data, seperti akses, perubahan, dan penghapusan data.

Audit Trail digunakan untuk memeriksa aktivitas, mendeteksi pelanggaran keamanan, dan menelusuri pengguna yang melakukan suatu operasi.

## Soal 5 — Covert Channel

Soal:

Penerapan covert channels merupakan salah satu contoh dari...

Pilihan: Inference Control, Access Control, Flow Control, Encryption.

Jawaban: Flow Control.

Penjelasan:

Covert Channel merupakan saluran tersembunyi yang memungkinkan informasi berpindah secara tidak sah dari tingkat keamanan lebih tinggi ke tingkat lebih rendah.

Covert Channel dibagi menjadi:

- Storage Channel: Mengirim informasi melalui perubahan kondisi atau sumber daya sistem.
    
- Timing Channel: Mengirim informasi melalui perbedaan waktu kejadian atau eksekusi.
    

Covert Channel dibahas dalam Flow Control karena berkaitan dengan pengaturan aliran informasi.

## Soal 6 — Hak Akses DBA

Soal:

Seorang DBA dapat melakukan pemberian akses baik pada level akun maupun relasi.

Jawaban: True.

Penjelasan:

DBA dapat mengelola privilege pada dua level:

|Level|Contoh|
|---|---|
|Account Level|CREATE TABLE, CREATE VIEW, ALTER, DROP|
|Relation Level|SELECT, INSERT, UPDATE, DELETE pada tabel tertentu|

DBA memiliki wewenang mengelola hak akses pengguna pada level akun maupun relasi.

## Soal 7 — Star Property

Soal:

Pada star property, subject S tidak diperbolehkan untuk menulis pada objek O kecuali `class(S) <= class(O)`.

Jawaban: True.

Penjelasan:

Berdasarkan Bell-LaPadula:

|Aturan|Kondisi|Prinsip|
|---|---|---|
|Simple Security Property|`class(S) ≥ class(O)`|No Read Up|
|Star Property|`class(S) ≤ class(O)`|No Write Down|

Star Property hanya memperbolehkan penulisan ke tingkat keamanan yang sama atau lebih tinggi.

## Soal 8 — Public-Key Encryption

Soal:

Pada public-key encryption digunakan kunci yang sama untuk proses encryption dan decryption.

Jawaban: False.

Penjelasan:

Public-Key Encryption merupakan Asymmetric Encryption yang menggunakan dua kunci berbeda.

|Jenis|Encryption|Decryption|
|---|---|---|
|Symmetric Encryption|Kunci yang sama|Kunci yang sama|
|Asymmetric Encryption|Public Key|Private Key|

Jadi, penggunaan satu kunci yang sama merupakan karakteristik Symmetric Encryption, bukan Public-Key Encryption.

## Soal 9 — Discretionary Access Control (DAC)

Soal:

Sebuah perusahaan memiliki relasi Pegawai, Departemen, Lokasi, dan Jabatan.

Pengguna yang terlibat:

- Devan: Manajer untuk pegawai ID 101, 102, 103, 104, 105 dan memiliki IDPegawai 120.
    
- Jimmy: Staf HRD Provinsi Jawa Barat.
    
- Karin: Direktur Utama.
    
- SIP: Sistem informasi untuk menampilkan data pegawai perusahaan.
    

Buatlah model akses DAC antara semua pengguna dengan relasi atau view, beserta script view yang diperlukan.

### Jawaban

Model hak akses DAC:

|User|Hak akses|
|---|---|
|Devan|SELECT pada `v_devan`|
|Jimmy|SELECT pada `v_hrd_jabar`|
|Karin|SELECT pada seluruh tabel|
|SIP|SELECT pada `v_sip`|

Asumsi: Seluruh pengguna hanya membutuhkan hak baca. SIP hanya menampilkan informasi direktori pegawai dan tidak menampilkan data sensitif.

SQL pembuatan view:

```
-- View Devan
CREATE VIEW v_devan AS
SELECT *
FROM Pegawai
WHERE IDPegawai IN (101,102,103,104,105,120);

-- View Jimmy
CREATE VIEW v_hrd_jabar AS
SELECT p.*
FROM Pegawai p
JOIN Jabatan j ON p.IDJabatan = j.IDJabatan
JOIN Departemen d ON j.IDDepartemen = d.IDDepartemen
JOIN Lokasi l ON d.IDLokasi = l.IDLokasi
WHERE l.Provinsi = 'Jawa Barat';

-- View SIP
CREATE VIEW v_sip AS
SELECT p.IDPegawai, p.Nama,
       j.NamaJabatan, d.NamaDepartemen,
       l.Kota, l.Provinsi
FROM Pegawai p
JOIN Jabatan j ON p.IDJabatan = j.IDJabatan
JOIN Departemen d ON j.IDDepartemen = d.IDDepartemen
JOIN Lokasi l ON d.IDLokasi = l.IDLokasi;
```

SQL pemberian hak akses:

```
GRANT SELECT ON v_devan TO devan;
GRANT SELECT ON v_hrd_jabar TO jimmy;
GRANT SELECT ON v_sip TO sip;

GRANT SELECT ON Pegawai TO karin;
GRANT SELECT ON Departemen TO karin;
GRANT SELECT ON Jabatan TO karin;
GRANT SELECT ON Lokasi TO karin;
```

### Penjelasan

DAC memberikan hak akses berdasarkan kebutuhan setiap pengguna menggunakan `GRANT` dan `REVOKE`.

- Devan hanya dapat melihat informasi pegawai yang menjadi tanggung jawabnya dan dirinya sendiri.
    
- Jimmy hanya dapat melihat pegawai pada wilayah Jawa Barat melalui JOIN antara Pegawai, Jabatan, Departemen, dan Lokasi.
    
- Karin memiliki akses baca seluruh tabel karena diasumsikan memerlukan informasi perusahaan secara menyeluruh.
    
- SIP menggunakan view khusus agar hanya informasi yang diperlukan untuk direktori pegawai ditampilkan.
    

Penggunaan view memungkinkan pembatasan baris dan kolom tanpa memberikan akses langsung ke seluruh isi tabel.

## Soal 10 — Mandatory Access Control (MAC)

Soal:

Diketahui empat tingkat keamanan:

\[ TS \ge S \ge C \ge U \]

Dengan tabel Karyawan:

|IDKaryawan|Nama|TanggalLahir|NilaiKinerja|
|---|---|---|---|
|1234567891 (S)|Jonathan Christie (U)|15 September 1997 (C)|Sangat Baik (S)|
|1235674120 (S)|Anthony Sinisuka (C)|20 Oktober 1996 (C)|Baik (S)|

Pertanyaan:

1. Gambarkan data yang dapat dilihat Harry dengan klasifikasi Secret.
    
2. Gambarkan data yang dapat dilihat Edward dengan klasifikasi Unclassified.
    
3. Apakah Harry dapat menulis data TanggalLahir dengan klasifikasi Confidential?
    

### Jawaban

1. Data yang dilihat Harry (Secret)

|IDKaryawan|Nama|TanggalLahir|NilaiKinerja|
|---|---|---|---|
|1234567891|Jonathan Christie|15 September 1997|Sangat Baik|
|1235674120|Anthony Sinisuka|20 Oktober 1996|Baik|

Harry dapat melihat seluruh data karena semua atribut memiliki klasifikasi sama atau lebih rendah daripada Secret.

2. Data yang dilihat Edward (Unclassified)

|IDKaryawan|Nama|TanggalLahir|NilaiKinerja|
|---|---|---|---|
|NULL|Jonathan Christie|NULL|NULL|

Edward hanya dapat melihat data dengan klasifikasi Unclassified.

3. Apakah Harry dapat menulis TanggalLahir (C)?

Tidak bisa, karena klasifikasi Harry adalah Secret (S), sedangkan TanggalLahir memiliki klasifikasi Confidential (C).

Berdasarkan Star Property:

\[ class(S)\le class(O) \]

\[ S \not\le C \]

Sehingga operasi WRITE ditolak.

### Penjelasan

MAC mengatur akses menggunakan klasifikasi keamanan pada setiap pengguna dan data.

Menurut model Bell-LaPadula:

- READ: Pengguna hanya dapat membaca data yang klasifikasinya sama atau lebih rendah (No Read Up).
    
- WRITE: Pengguna hanya dapat menulis ke data yang klasifikasinya sama atau lebih tinggi (No Write Down).
    

Harry (S) dapat membaca seluruh data berklasifikasi S, C, dan U. Edward (U) hanya dapat membaca data berklasifikasi U, yaitu nama Jonathan Christie.

Harry tidak diperbolehkan menulis data berklasifikasi C karena penulisan dari tingkat S ke C melanggar Star Property.

## Ringkasan Jawaban 10 Soal

|No.|Materi|Jawaban|
|---|---|---|
|1|Ancaman Keamanan|Loss of Confidentiality|
|2|Mekanisme Keamanan|Reinforce Doors|
|3|Perlindungan Data Individu|Inference Control|
|4|Log Aktivitas Database|Audit Trail|
|5|Covert Channel|Flow Control|
|6|Hak Akses DBA|True|
|7|Star Property|True|
|8|Public-Key Encryption|False|
|9|DAC|GRANT SELECT dan VIEW berdasarkan kebutuhan pengguna|
|10|MAC|Harry: semua data; Edward: hanya data U; Harry tidak boleh WRITE ke C|

Catatan Obsidian: Seluruh struktur di atas menggunakan heading, tabel, dan blok SQL Markdown yang dapat disalin ke catatan Obsidian. Bagian Jawaban dapat digunakan untuk pengumpulan, sedangkan bagian Penjelasan merupakan bahan pembelajaran.