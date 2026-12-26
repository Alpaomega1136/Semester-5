![[Pasted image 20261102092357.png]]


# Soal 2 — Missing Attribute Values (C4.5)

## Pertanyaan

*What are Examples (instances) for Outlook = Sunny and what is the weight for instance with Outlook = ? related with Outlook = Sunny?*

**Tujuan:**
1. Menentukan instance yang termasuk dalam cabang `Outlook = Sunny`.
2. Menghitung bobot (*weight*) instance dengan `Outlook = ?` terhadap cabang Sunny.

## Langkah 1 — Menentukan Instance Outlook = Sunny

Berdasarkan dataset, diperoleh 5 instance dengan nilai `Outlook = Sunny`.

| No. | Outlook | Temp | Humidity | Windy | Class |
|---|---|---|---|---|---|
| 1 | Sunny | 75 | 70 | TRUE | Play |
| 2 | Sunny | 80 | 90 | TRUE | Don't Play |
| 3 | Sunny | 85 | 85 | FALSE | Don't Play |
| 4 | Sunny | 72 | 95 | FALSE | Don't Play |
| 5 | Sunny | 69 | 70 | FALSE | Play |

Jumlah instance Sunny:

$$
|S_{Sunny}|=5
$$

Distribusi kelas:
- Play = 2 instance
- Don't Play = 3 instance

Kelima instance tersebut mempunyai bobot 1 karena nilai Outlook-nya diketahui.

## Langkah 2 — Mengidentifikasi Missing Value

Terdapat satu instance dengan nilai Outlook yang tidak diketahui (`?`).

| Outlook | Temp | Humidity | Windy | Class |
|---|---|---|---|---|
| ? | 72 | 90 | TRUE | Play |

Instance ini tidak dapat langsung dimasukkan sepenuhnya ke salah satu cabang.

Menurut pendekatan C4.5, instance dengan nilai atribut yang hilang didistribusikan secara fraksional ke setiap cabang berdasarkan proporsi nilai atribut yang diketahui.

## Langkah 3 — Menghitung Jumlah Instance yang Diketahui

Jumlah seluruh instance:

$$
|S|=14
$$

Jumlah instance dengan Outlook tidak diketahui:

$$
|S_{missing}|=1
$$

Jumlah instance dengan Outlook diketahui:

$$
|S_{known}|=14-1=13
$$

Distribusi Outlook yang diketahui:

| Outlook | Jumlah |
|---|---:|
| Sunny | 5 |
| Overcast | 3 |
| Rain | 5 |
| **Total** | **13** |

## Langkah 4 — Menghitung Weight Missing Instance untuk Sunny

Rumus bobot yang digunakan:

$$
w_{Sunny}=\frac{|S_{Sunny}|}{|S_{known}|}
$$

Substitusi:

$$
w_{Sunny}=\frac{5}{13}
$$

Hasil:

$$
\boxed{w_{Sunny}=0.3846}
$$

Artinya, instance `Outlook = ?` memberikan kontribusi bobot sebesar **0.3846** ketika didistribusikan ke cabang Sunny.

Sebagai pemeriksaan, bobot untuk cabang lainnya:

**Overcast:**

$$
w_{Overcast}=\frac{3}{13}=0.2308
$$

**Rain:**

$$
w_{Rain}=\frac{5}{13}=0.3846
$$

Jumlah seluruh bobot:

$$
\frac{5}{13}+\frac{3}{13}+\frac{5}{13}=1
$$

Dengan demikian, satu instance missing didistribusikan ke seluruh cabang dengan total bobot tetap 1.

## Langkah 5 — Menentukan Instance Akhir pada Cabang Sunny

Setelah pembobotan, cabang Sunny memiliki:

| No. | Outlook Asli | Humidity | Class | Weight |
|---|---|---:|---|---:|
| 1 | Sunny | 70 | Play | 1 |
| 2 | Sunny | 90 | Don't Play | 1 |
| 3 | Sunny | 85 | Don't Play | 1 |
| 4 | Sunny | 95 | Don't Play | 1 |
| 5 | Sunny | 70 | Play | 1 |
| 6 | ? | 90 | Play | 0.3846 |

Jumlah bobot efektif:

$$
W_{Sunny}=5(1)+0.3846
$$

$$
\boxed{W_{Sunny}=5.3846}
$$

### Distribusi Kelas Setelah Pembobotan

**Kelas Play:**

Terdapat 2 instance asli Play dan 1 instance missing dengan kelas Play.

$$
W_{Play}=2(1)+0.3846
$$

$$
\boxed{W_{Play}=2.3846}
$$

**Kelas Don't Play:**

Terdapat 3 instance asli Don't Play.

$$
W_{Don'tPlay}=3(1)
$$

$$
\boxed{W_{Don'tPlay}=3}
$$

Verifikasi total bobot:

$$
W_{Sunny}=W_{Play}+W_{Don'tPlay}
$$

$$
5.3846=2.3846+3
$$

## Kesimpulan

1. Terdapat **5 instance asli** dengan `Outlook = Sunny`, yang masing-masing berbobot 1.
2. Terdapat **1 instance dengan Outlook = ?** yang didistribusikan ke cabang Sunny.
3. Bobot instance missing untuk cabang Sunny:

$$
\boxed{w=\frac{5}{13}=0.3846}
$$

4. Jumlah bobot efektif pada cabang Sunny:

$$
\boxed{W_{Sunny}=5.3846}
$$

5. Distribusi kelas akhirnya:

$$
\boxed{Play=2.3846}
$$

$$
\boxed{Don'tPlay=3}
$$

**Catatan:** Bobot 0.3846 hanya berlaku untuk kontribusi instance `Outlook = ?` pada cabang Sunny. Kelima instance dengan Outlook yang sudah diketahui tetap mempunyai bobot 1.

Hasil distribusi berbobot ini digunakan pada soal nomor 3 untuk menghitung Entropy dan menentukan threshold terbaik atribut Humidity.
