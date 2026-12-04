# SPEC — Anggaran Pernikahan

UAS Pemrograman Mobile TI PAGI1 (Jumat). Brief bertanggal 2 Desember 2026.
Mahasiswa: 2401020108 Putu Satria Prana Temaja.
Nama aplikasi: Anggaran Pernikahan.

Dokumen ini adalah kontrak. Angka, nama kategori, dan rumus tidak boleh diubah.

## Keputusan

Opsi A, yang dipakai: aplikasi Flutter offline. Data tersimpan di HP lewat sqflite. Pola kode mengikuti tugas kelompok yang sudah ada: `pages/`, `models/`, `database/`, `setState`. Tidak ada server.

Opsi B, tidak dipakai: Flutter plus layanan awan. Sidang harus tetap jalan tanpa internet dan tanpa kunci layanan.

Opsi tampilan A, yang dipakai: Material 3, bahasa Indonesia, warna hangat, empat tab.
Opsi tampilan B, tidak dipakai: ilustrasi berat dan unduhan huruf saat aplikasi jalan.

Repo GitHub privat di akun PutuSatria-hash. Commit hanya atas nama Putu Satria. Jangan menayangkan ke Play Store. Jangan mengubah repo tugas kelompok.

## Yang harus bisa dilakukan

1. Menyimpan total anggaran dan tanggal acara.
2. Menampilkan enam kategori dan alokasinya.
3. Menyimpan data vendor dan biayanya.
4. Mencatat DP dan pelunasan.
5. Menampilkan sisa anggaran per kategori.
6. Bonus: daftar tamu dengan status konfirmasi hadir.

## Kategori

Persen diambil dari total anggaran.

| Id | Nama | Persen |
| --- | --- | --- |
| katering | Katering | 40 |
| gedung | Gedung | 20 |
| dekorasi | Dekorasi | 10 |
| busana | Busana | 10 |
| dokumentasi | Dokumentasi | 10 |
| lain | Lain-lain | 10 |

Alokasi = total anggaran × persen ÷ 100, pembagian bilangan bulat.
Jika jumlah enam alokasi kurang dari total karena pembulatan, selisih rupiah ditambahkan ke Lain-lain.
Kategori tidak boleh dihapus atau ditambah.

## Rumus katering

Jumlah porsi = pembulatan ke atas dari jumlah tamu × 1,1.
Hitungan utuh: `(jumlahTamu * 11 + 9) ~/ 10`.
Biaya katering = jumlah porsi × harga per porsi.

Biaya kategori Katering selalu dari rumus ini, bukan dari jumlah biaya vendor.
Cukup satu vendor katering, untuk nama, DP, dan pelunasan. Vendor katering kedua ditolak.
Biaya vendor katering tidak disimpan sebagai sumber. Yang disimpan: jumlah tamu dan harga per porsi pada data acara.

## Vendor kategori lain

Boleh lebih dari satu. Biaya kategori = jumlah biaya vendor pada kategori itu.
Biaya diisi manual, bilangan bulat rupiah, tidak boleh negatif.

## DP dan pelunasan

Nominal pelunasan = biaya − DP.
DP di bawah 0 atau di atas biaya ditolak.
Masing-masing punya status belum dibayar atau sudah dibayar.
Tanggal paling lambat pelunasan = tanggal acara dikurangi 14 hari, hitungan tanggal tanpa jam.
Pada tanggal itu sendiri belum disebut terlambat.
Terlambat bila hari ini sesudah tanggal itu dan pelunasan belum lunas.
Jika tanggal acara kosong, tanggal pelunasan kosong dan peringatan terlambat tidak muncul.

## Peringatan

- Biaya satu kategori lebih besar dari alokasinya. Sama dengan alokasi tidak memunculkan peringatan.
- Jumlah seluruh biaya lebih besar dari total anggaran. Sama dengan total tidak memunculkan peringatan.
- Pelunasan vendor belum lunas dan sudah lewat tanggal paling lambat.

Sisa kategori = alokasi − biaya. Boleh negatif. Negatif tetap ditampilkan, bersama peringatan.

Daftar tamu tidak mengubah jumlah tamu pada rumus katering. Jumlah tamu rencana diubah di data acara.

## Contoh yang wajib lulus

- Anggaran Rp100.000.000 menghasilkan alokasi katering Rp40.000.000.
- 300 tamu dan Rp45.000 per porsi menghasilkan 330 porsi dan biaya Rp14.850.000.
- Dekorasi Rp12.000.000 dengan alokasi Rp10.000.000 memunculkan peringatan.
- Acara 20 Juni 2027 menghasilkan batas pelunasan 6 Juni 2027.
- 1 tamu menghasilkan 2 porsi. 10 tamu menghasilkan 11 porsi. 0 tamu menghasilkan 0 porsi.
- Biaya sama dengan alokasi tidak memunculkan peringatan.
- Selisih pembulatan alokasi masuk ke Lain-lain.

## Tampilan

Empat tab: Beranda, Anggaran, Vendor, Tamu.
Halaman data acara dibuka dari Beranda, bukan tab kelima.
Form vendor dibuka dari daftar vendor.

Bahasa antarmuka Indonesia.
Uang: `Rp100.000.000`, tanpa spasi, tanpa desimal. Negatif: `-Rp10.000`.
Tanggal: `20 Juni 2027`. Nama bulan ditulis di kode, jangan mengikuti bahasa HP.

Warna:

- latar `#FBF7F2`
- teks `#1C1917`
- aksen `#8C6A3D`
- kartu putih
- bahaya `#9F2D2D`
- aman `#2F6B4F`

Peringatan berupa kalimat, bukan warna saja.
Jangan memakai paket yang mengunduh huruf saat aplikasi dibuka.

Beranda: total anggaran, tanggal acara, sisa total, peringatan total bila ada, ringkasan sisa enam kategori, tombol ubah data acara. Jika anggaran masih 0 dan tanggal kosong, tampilkan ajakan mengisi data acara.

Anggaran: enam kartu. Tiap kartu memuat nama, persen, alokasi, terpakai, sisa, dan kalimat peringatan bila terpakai melebihi alokasi.

Vendor: daftar, tambah, ubah, hapus. Form memuat nama, kategori, biaya, DP, status DP, nominal pelunasan otomatis, status pelunasan, dan tanggal paling lambat. Biaya terkunci bila kategori Katering, dengan kalimat bahwa biaya mengikuti jumlah tamu dan harga per porsi.

Tamu: nama dan status Menunggu, Hadir, atau Tidak hadir. Boleh tambah, ubah, hapus. Tampilkan jumlah tiap status. Tampilkan kalimat bahwa jumlah tamu katering diubah di data acara.

Data acara: total anggaran, tanggal, jumlah tamu, harga per porsi, lalu pratinjau porsi, biaya katering, enam alokasi, dan tanggal pelunasan.

## Data

Satu baris acara, id selalu 1.
Enam baris kategori dibuat saat basis data pertama kali dibuat.
Uang dan jumlah disimpan sebagai bilangan bulat. Tanggal disimpan `YYYY-MM-DD` atau kosong.

Tabel `acara`: id, total_anggaran, tanggal_acara, jumlah_tamu, harga_per_porsi.
Tabel `kategori`: id, nama, persen, urutan.
Tabel `vendor`: id, nama, kategori_id, biaya, dp, dp_lunas, pelunasan_lunas.
Tabel `tamu`: id, nama, status (`menunggu`, `hadir`, `tidak_hadir`).

## Kode

Folder proyek: `C:\Users\Satria Prana\Downloads\OpenBot-Project\Anggaran-Pernikahan`
Paket: `anggaran_pernikahan`
Org Android: `com.putusatria`

Struktur:

- `lib/logic/anggaran_rumus.dart` untuk rumus murni, tanpa Flutter dan tanpa basis data
- `lib/models/`
- `lib/database/app_database.dart`
- `lib/pages/`
- `lib/theme/app_theme.dart`
- `test/anggaran_rumus_test.dart`

Ikuti kebiasaan tugas kelompok ini:

- `setState` yang memuat Future memakai badan blok, bukan panah.
- Setelah `await`, cek `mounted` sebelum mengubah tampilan.
- Nyalakan `PRAGMA foreign_keys`.
- Jangan Riverpod, Firebase, atau HTTP.

Karena path Windows pengguna mengandung spasi, dev dependency dikunci:

- `sqflite_common_ffi: 2.3.6`
- `sqlite3: 2.9.0`

`sqflite` tetap untuk HP. Uji widget yang membuka basis data memakai `databaseFactoryFfiNoIsolate`.

## Selesai bila

- `flutter test` lulus, termasuk delapan contoh di atas.
- `flutter analyze` tidak punya error.
- Empat contoh brief bisa dilihat di aplikasi.
- APK rilis terbuat. Pemasangan ke HP dilakukan bila ada perangkat yang terhubung.
- Tidak ada kunci, tidak ada layanan luar, tidak ada data yang dikirim ke luar HP.
