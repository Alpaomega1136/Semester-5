![[Pasted image 20260925080436.png]]
### 1. Memperbaiki penggunaan query pada SELECT *

Informasi yang dibutuhkan adalah berupa atribut nama pelanggan , alamat, tanggal pinjam, dan biaya yang digunakan. sehingga select dapat diubah menjadi :

> SELECT Pelanggan.nama, Pelanggan.alamat, Peminjaman.tanggal, Peminjaman.biaya

### 2. Menggantukan implicit join menjadi explicit join 

Penggunaan implicit join dapat diganti menjadi explicit join agar kondisi join antartabel dapat ditulis secara lebih jelas dan terpisah dari kondisi filtering pada WHERE. Sehingga query tersebut menjadi :

> FROM Buku
> 
> JOIN Peminjaman ON Buku.bid = Peminjaman.Bid
> 
> JOIN Pelanggan ON Pelanggan.pid = Peminjaman.pid

### 3. Menggunakan hash index pada Buku.penulis

Penggunaan LIKE termasuk operasi perbandingan yang paling lambat dan informasi yang diminta secara spesifik adalah buku kerya Andrea Hirata sehingga Query terkait ini dapat diubah menjadi :

> Buku.penulis = ‘Andrea Hirata’

### 4. Mengganti penggunaan fungsi YEAR() pada atribut tanggal

Pada Query, nilai tahun diambil menggunnakan fungsi YEAR( ) yang dimana biaya dan proses yang dilakukan sedikit lebih mahal dari pada langsung membandingkan atribut tanggal. Sehingga query terkait ini dapat diubah menjadi :

> AND (  
> ( Peminjaman.tanggal >= ‘2010-01-01’ AND Peminjaman.tanggal < '2011-01-01' )  
> OR ( Peminjaman.tanggal >= ‘2020-01-01’ AND Peminjaman.tanggal < '2021-01-01' )  
> )

### 5. Menambahkan Index pada tabel Peminjaman

ukuran tabel Peminjaman memiliki 100.000 tuple . Karena Peminjaman jauh lebih besar dari pada tabel lainnnya, maka diperlukan index untuk mengurangi waktu dan cost yang ada. Karena query sering mengakses peminjman berdasarkan tanggal, maka diberikan index pada kedua atribut tersebut. Sehingga diberikan query ini sebelum mengeksekusi query tersebut :

> CREATE INDEX idx_peminjaman_tanggal
> 
> ON Peminjaman(tanggal);

### Query Final

> SELECT Pelanggan.nama, Pelanggan.alamat, Peminjaman.tanggal, Peminjaman.biaya
> 
> FROM  Buku
> 
> JOIN Peminjaman ON Buku.bid = Peminjaman.bid
> 
> JOIN Pelanggan ON Pelanggan.pid = Peminjaman.pid
> 
> WHERE Buku.penulis = ‘Andrea Hirata’
> 
> AND (
> 
> ( Peminijaman.tanggal >= ‘2020-01-01’ AND Peminjaman.tanggal < ‘2011-01-01’)
> 
> OR (Peminjaman.tanggal >= ‘2020-01-01’ AND Peminjaman.tanggal < ‘2021-01-01’)
> 
> );