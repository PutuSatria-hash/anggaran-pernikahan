# Anggaran Pernikahan

**Unduh aplikasi Android:** [📲 Download APK v1.0.0](https://github.com/PutuSatria-hash/anggaran-pernikahan/releases/download/v1.0.0/Anggaran-Pernikahan-v1.0.0.apk)

Aplikasi Flutter untuk membantu calon pengantin merencanakan anggaran, mencatat vendor dan pembayaran, serta mengelola daftar tamu.

## Pasang di HP Android

1. Buka tautan **Download APK** di atas dari HP.
2. Setelah selesai diunduh, buka file `Anggaran-Pernikahan-v1.0.0.apk`.
3. Jika Android meminta izin, izinkan pemasangan aplikasi untuk browser atau aplikasi File yang digunakan.
4. Kembali ke file APK lalu tekan **Instal**.

> APK ini untuk Android. Pemasangan dari luar Play Store mungkin memerlukan izin “Instal aplikasi tidak dikenal” pada perangkat.

## Fitur

- Mencatat data acara dan anggaran.
- Membagi anggaran ke kategori katering, gedung, dekorasi, busana, dokumentasi, dan lainnya.
- Menghitung kebutuhan porsi katering berdasarkan jumlah tamu.
- Mencatat vendor, uang muka (DP), dan pelunasan.
- Mencatat tamu serta status kehadiran.
- Menampilkan peringatan ketika biaya melewati alokasi.

## Contoh perhitungan

Dengan anggaran Rp100.000.000, alokasi katering adalah 40% atau Rp40.000.000. Untuk 300 tamu, aplikasi menghitung 330 porsi. Jika harga per porsi Rp45.000, biaya katering menjadi Rp14.850.000.

Batas pelunasan vendor ditetapkan paling lambat 14 hari sebelum acara.

## Penyimpanan data

Data disimpan secara lokal di perangkat dan tidak memerlukan server. Data tidak otomatis tersinkron ke perangkat lain.

## Untuk pengembang

Proyek dibuat dengan Flutter dan Dart.

```powershell
flutter pub get
flutter test
flutter run
```

Untuk membangun APK rilis sendiri:

```powershell
flutter build apk --release
```

Rincian kebutuhan aplikasi tersedia di [SPEC.md](SPEC.md).

## Tautan

- [Semua rilis dan unduhan](https://github.com/PutuSatria-hash/anggaran-pernikahan/releases)
- [Kode sumber](https://github.com/PutuSatria-hash/anggaran-pernikahan)
