# Anggaran Pernikahan

Aplikasi Flutter untuk UAS Pemrograman Mobile TI PAGI1 (Jumat).

2401020108 · Putu Satria Prana Temaja

Aplikasi ini membantu calon pengantin mencatat anggaran, vendor, DP, pelunasan, dan daftar tamu. Data tinggal di HP. Tidak ada server.

## Aturan yang dihitung aplikasi

- Alokasi awal: Katering 40%, Gedung 20%, Dekorasi 10%, Busana 10%, Dokumentasi 10%, Lain-lain 10%.
- Jumlah porsi katering = pembulatan ke atas dari jumlah tamu × 1,1.
- Biaya katering = jumlah porsi × harga per porsi.
- Peringatan muncul bila biaya satu kategori melebihi alokasinya, atau total biaya melebihi total anggaran.
- Pelunasan vendor paling lambat 14 hari sebelum acara.

Contoh: anggaran Rp100.000.000 memberi alokasi katering Rp40.000.000. 300 tamu dengan Rp45.000 per porsi menjadi 330 porsi dan Rp14.850.000. Acara 20 Juni 2027 punya batas pelunasan 6 Juni 2027.

Rincian kontrak ada di [SPEC.md](SPEC.md).

## Menjalankan

```powershell
flutter pub get
flutter test
flutter run
```

APK rilis:

```powershell
flutter build apk --release
```

Berkas APK berada di `build\app\outputs\flutter-apk\app-release.apk`. Salin ke HP, lalu pasang. HP perlu mengizinkan pemasangan dari berkas.

## Repo

https://github.com/PutuSatria-hash/anggaran-pernikahan
