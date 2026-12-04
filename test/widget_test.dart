import 'dart:async';

import 'package:anggaran_pernikahan/database/app_database.dart';
import 'package:anggaran_pernikahan/main.dart';
import 'package:anggaran_pernikahan/models/acara.dart';
import 'package:anggaran_pernikahan/models/tamu.dart';
import 'package:anggaran_pernikahan/models/vendor.dart';
import 'package:anggaran_pernikahan/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Menjalankan bingkai sampai animasi pendek selesai, dengan batas jumlah
/// bingkai. Dipakai menggantikan pumpAndSettle agar uji tidak bisa menggantung.
Future<void> tenang(WidgetTester tester, {int bingkai = 12}) async {
  for (var i = 0; i < bingkai; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// Menggulir daftar ke atas sampai teks yang dicari terlihat.
///
/// Daftar dibangun bertahap dan tidak bisa digulir melewati ujungnya, jadi
/// pencarian selalu dimulai dari puncak daftar. Batasnya jumlah langkah,
/// bukan waktu, supaya tidak menunggu tanpa akhir.
Future<void> gulirKe(WidgetTester tester, Finder target) async {
  final Finder daftar = find.byType(Scrollable);
  if (!tester.any(daftar)) {
    return;
  }
  final Finder daftarPertama = daftar.first;
  for (var i = 0; i < 8; i++) {
    await tester.drag(daftarPertama, const Offset(0, 900));
    await tester.pump();
  }
  for (var i = 0; i < 40; i++) {
    if (tester.any(target)) {
      await tenang(tester, bingkai: 4);
      return;
    }
    await tester.drag(daftarPertama, const Offset(0, -160));
    await tester.pump();
  }
}

/// Menggulir menu dropdown yang sedang terbuka sampai pilihan terlihat.
///
/// Menu berada di lapisan teratas, jadi Scrollable terakhir milik menu itu.
/// Pilihan yang sedang terpilih bisa berada di mana saja, jadi menu digulir
/// dua arah dengan batas langkah. Pencarian memakai finder biasa, bukan .last,
/// supaya tidak melempar saat pilihan belum terbangun.
Future<void> gulirMenuKe(WidgetTester tester, Finder target) async {
  final Finder menu = find.byType(Scrollable).last;
  for (final double arah in <double>[-1, 1]) {
    for (var i = 0; i < 14; i++) {
      if (tester.any(target)) {
        await tenang(tester, bingkai: 4);
        return;
      }
      await tester.drag(
        menu,
        Offset(0, 120 * arah),
        warnIfMissed: false,
      );
      await tester.pump();
    }
  }
  await tenang(tester, bingkai: 4);
}

/// Membuka tab berdasarkan label NavigationBar.
Future<void> bukaTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tenang(tester);
}

/// Basis data uji yang menahan penyimpanan sampai dilepas.
///
/// Dipakai untuk memastikan form tidak bisa ditutup selama menyimpan.
class _DatabaseTertunda extends AppDatabase {
  _DatabaseTertunda()
    : super(
        factory: databaseFactoryFfiNoIsolate,
        namaBerkas: inMemoryDatabasePath,
      );

  final Completer<void> _pintu = Completer<void>();
  bool sedangMenyimpan = false;

  void lepaskan() {
    if (!_pintu.isCompleted) {
      _pintu.complete();
    }
  }

  @override
  Future<void> simpanAcara(Acara acara) async {
    sedangMenyimpan = true;
    await _pintu.future;
    sedangMenyimpan = false;
    await super.simpanAcara(acara);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    // Setiap uji memakai basis data dalam memori, tanpa berkas di disk.
    AppDatabase.instance = AppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      namaBerkas: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await AppDatabase.instance.tutup();
  });

  testWidgets('empat tab tampil dan tab lain hanya punya angka di Beranda', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Anggaran'), findsOneWidget);
    expect(find.text('Vendor'), findsOneWidget);
    expect(find.text('Tamu'), findsOneWidget);
    // NavigationBar tidak ikut menampung layar dorongan.
    expect(find.text('Ubah data acara'), findsNothing);
    expect(find.text('Isi data acara'), findsOneWidget);
  });

  testWidgets('keadaan kosong Beranda menampilkan ajakan mengisi data acara', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    expect(find.text('Anggaran Pernikahan'), findsOneWidget);
    expect(find.text('Belum ada data acara'), findsOneWidget);
    expect(
      find.text(
        'Isi total anggaran dan tanggal acara agar alokasi enam kategori bisa '
        'dihitung.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sisa per kategori'), findsNothing);
  });

  testWidgets('data acara tersimpan dan ringkasan tampil di Beranda', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await tester.tap(find.text('Isi data acara'));
    await tenang(tester);

    expect(find.text('Data acara'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Total anggaran'),
      '100000000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Jumlah tamu rencana'),
      '300',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Harga per porsi'),
      '45000',
    );
    await tester.pump();

    // Pratinjau katering langsung mengikuti rumus.
    await gulirKe(tester, find.text('330 porsi'));
    expect(find.text('330 porsi'), findsOneWidget);
    expect(find.text('Rp14.850.000'), findsOneWidget);
    expect(
      find.text('Porsi = jumlah tamu × 1,1, dibulatkan ke atas.'),
      findsOneWidget,
    );

    // Alokasi pratinjau sebelum disimpan.
    await gulirKe(tester, find.text('Rp40.000.000'));
    expect(find.text('Rp40.000.000'), findsOneWidget);

    // Kartu pelunasan ada di bawah kartu alokasi.
    await gulirKe(
      tester,
      find.text('Isi tanggal acara untuk melihat batas pelunasan.'),
    );
    expect(
      find.text('Isi tanggal acara untuk melihat batas pelunasan.'),
      findsOneWidget,
    );

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);

    expect(find.text('Data acara disimpan.'), findsOneWidget);
    expect(find.text('Rp100.000.000'), findsOneWidget);
    expect(find.text('Rp85.150.000'), findsOneWidget);
    expect(find.text('Belum diisi'), findsOneWidget);
    // Sisa Katering = alokasi 40.000.000 - biaya 14.850.000.
    expect(find.text('Rp25.150.000'), findsOneWidget);
    await gulirKe(tester, find.text('Ubah data acara'));
    expect(find.text('Ubah data acara'), findsOneWidget);
  });

  testWidgets('tab Anggaran menampilkan enam kategori tanpa tombol data acara', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(nama: 'Dekor Melati', kategoriId: 'dekorasi', biaya: 12000000),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Anggaran');

    expect(find.text('Katering'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('Rp40.000.000'), findsOneWidget);
    expect(find.text('330 porsi × Rp45.000'), findsOneWidget);
    expect(find.text('Ubah data acara'), findsNothing);
    expect(find.text('Isi data acara'), findsNothing);

    for (final String nama in <String>[
      'Gedung',
      'Dekorasi',
      'Busana',
      'Dokumentasi',
      'Lain-lain',
    ]) {
      await gulirKe(tester, find.text(nama));
      expect(find.text(nama), findsOneWidget);
    }

    await gulirKe(
      tester,
      find.text('Terpakai Rp12.000.000 melebihi alokasi Rp10.000.000.'),
    );
    expect(
      find.text('Terpakai Rp12.000.000 melebihi alokasi Rp10.000.000.'),
      findsOneWidget,
    );
    // Sisa dekorasi 10.000.000 - 12.000.000 tetap negatif.
    expect(find.text('-Rp2.000.000'), findsOneWidget);
  });

  testWidgets('tab Anggaran kosong menampilkan kartu info dan enam Rp0', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Anggaran');

    expect(
      find.text(
        'Total anggaran belum diisi. Buka Beranda, lalu ketuk Ubah data acara.',
      ),
      findsOneWidget,
    );
    expect(find.text('Katering'), findsOneWidget);
    expect(find.text('Rp0'), findsWidgets);
    // Tanpa tombol ke Data acara di tab ini.
    expect(find.text('Ubah data acara'), findsNothing);
  });

  testWidgets('Beranda menandai kategori yang melebihi alokasi', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(nama: 'Dekor Melati', kategoriId: 'dekorasi', biaya: 12000000),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await gulirKe(tester, find.text('Melebihi alokasi'));
    expect(find.text('Melebihi alokasi'), findsOneWidget);
    expect(find.text('-Rp2.000.000'), findsOneWidget);
  });

  testWidgets('tab Vendor menyimpan vendor dan menghitung pelunasan', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');

    expect(find.text('Belum ada vendor'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah vendor'));
    await tenang(tester);

    expect(find.text('Tambah vendor'), findsOneWidget);
    // Simpan nonaktif selama kategori belum dipilih.
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama vendor'),
      'Sari Rasa',
    );
    await tester.tap(find.text('Pilih kategori.'));
    await tenang(tester);
    await tester.tap(find.text('Katering').last);
    await tenang(tester);

    // Kategori Katering: biaya terkunci dari rumus.
    expect(find.text('14850000'), findsOneWidget);
    expect(
      find.text(
        'Biaya katering mengikuti jumlah tamu dan harga per porsi di '
        'Data acara.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextField, 'DP'), '5000000');
    await tester.pump();

    await gulirKe(tester, find.text('Rp9.850.000'));
    expect(find.text('Rp9.850.000'), findsOneWidget);
    expect(find.text('6 Juni 2027'), findsOneWidget);

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);

    expect(find.text('Vendor disimpan.'), findsOneWidget);
    expect(find.text('Sari Rasa'), findsOneWidget);
    expect(find.text('Katering'), findsOneWidget);
    expect(find.text('Belum dibayar'), findsNWidgets(2));
    expect(find.textContaining('Rp9.850.000'), findsOneWidget);
  });

  testWidgets('DP melebihi biaya menahan simpan dan menampilkan pesan', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah vendor'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama vendor'),
      'Gedung Asri',
    );
    await tester.tap(find.text('Pilih kategori.'));
    await tenang(tester);
    await tester.tap(find.text('Gedung').last);
    await tenang(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Biaya'), '10000000');
    await tester.enterText(find.widgetWithText(TextField, 'DP'), '12000000');
    await tester.pump();

    await gulirKe(tester, find.text('DP tidak boleh lebih dari biaya.'));
    expect(find.text('DP tidak boleh lebih dari biaya.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );
  });

  testWidgets('vendor katering kedua ditolak di lapisan data', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanVendor(
      const Vendor(nama: 'Dapur Pertama', kategoriId: 'katering', biaya: 0),
    );
    await expectLater(
      AppDatabase.instance.simpanVendor(
        const Vendor(nama: 'Dapur Kedua', kategoriId: 'katering', biaya: 0),
      ),
      throwsArgumentError,
    );
  });

  testWidgets('data acara ditolak bila DP katering melebihi biaya baru', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    // Biaya katering 14.850.000, DP 10.000.000.
    await AppDatabase.instance.simpanVendor(
      const Vendor(
        nama: 'Sari Rasa',
        kategoriId: 'katering',
        biaya: 14850000,
        dp: 10000000,
      ),
    );

    // Turunkan tamu jadi 100: biaya baru 4.950.000, di bawah DP.
    await expectLater(
      AppDatabase.instance.simpanAcara(
        Acara(
          totalAnggaran: 100000000,
          tanggalAcara: DateTime(2027, 6, 20),
          jumlahTamu: 100,
          hargaPerPorsi: 45000,
        ),
      ),
      throwsStateError,
    );

    // Data acara dan DP vendor tidak berubah.
    final Acara acara = await AppDatabase.instance.ambilAcara();
    expect(acara.jumlahTamu, 300);
    final List<Vendor> vendor = await AppDatabase.instance.ambilVendor();
    expect(vendor.single.biaya, 14850000);
    expect(vendor.single.dp, 10000000);
  });

  testWidgets('layar data acara menampilkan pesan tolak DP katering', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(
        nama: 'Sari Rasa',
        kategoriId: 'katering',
        biaya: 14850000,
        dp: 10000000,
      ),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await gulirKe(tester, find.text('Ubah data acara'));
    await tester.tap(find.text('Ubah data acara'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Jumlah tamu rencana'),
      '100',
    );
    await tester.pump();

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);

    expect(
      find.text(
        'DP vendor katering lebih besar dari biaya katering yang baru. '
        'Sesuaikan DP vendor katering dulu.',
      ),
      findsOneWidget,
    );
    // Form tetap terbuka, data tidak tersimpan.
    expect(find.text('Data acara'), findsOneWidget);
    final Acara acara = await AppDatabase.instance.ambilAcara();
    expect(acara.jumlahTamu, 300);
  });

  testWidgets('biaya katering ikut turun bila DP masih di bawah biaya', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(
        nama: 'Sari Rasa',
        kategoriId: 'katering',
        biaya: 14850000,
        dp: 1000000,
      ),
    );

    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 100,
        hargaPerPorsi: 45000,
      ),
    );

    final List<Vendor> vendor = await AppDatabase.instance.ambilVendor();
    expect(vendor.single.biaya, 4950000);
    expect(vendor.single.dp, 1000000);
  });

  testWidgets('form vendor menolak kategori katering kedua', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanVendor(
      const Vendor(nama: 'Sari Rasa', kategoriId: 'katering', biaya: 0),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah vendor'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama vendor'),
      'Dapur Lain',
    );
    await tester.tap(find.text('Pilih kategori.'));
    await tenang(tester);
    await tester.tap(find.text('Katering').last);
    await tenang(tester);

    expect(
      find.text('Vendor katering sudah ada. Ubah vendor katering yang sudah ada.'),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );
  });

  testWidgets('mode ubah vendor memunculkan pesan DP tanpa menekan Simpan', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(nama: 'Dekor Melati', kategoriId: 'dekorasi', biaya: 12000000),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');

    // Ketuk kartu vendor untuk masuk mode Ubah.
    await tester.tap(find.text('Dekor Melati'));
    await tenang(tester);

    expect(find.text('Ubah vendor'), findsOneWidget);

    // Tanpa mengganti kategori dan tanpa menekan Simpan.
    await tester.enterText(find.widgetWithText(TextField, 'DP'), '13000000');
    await tester.pump();

    expect(find.text('DP tidak boleh lebih dari biaya.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );
  });

  testWidgets('hapus dari form ubah memakai pesan Vendor dihapus', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanVendor(
      const Vendor(nama: 'Dekor Melati', kategoriId: 'dekorasi', biaya: 12000000),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');

    await tester.tap(find.text('Dekor Melati'));
    await tenang(tester);

    await tester.tap(find.byTooltip('Hapus vendor'));
    await tenang(tester);

    expect(find.text('Hapus vendor?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tenang(tester);

    expect(find.text('Vendor dihapus.'), findsOneWidget);
    expect(find.text('Vendor disimpan.'), findsNothing);
    expect(find.text('Belum ada vendor'), findsOneWidget);
    final List<Vendor> sisa = await AppDatabase.instance.ambilVendor();
    expect(sisa, isEmpty);
  });

  testWidgets('pemilih tanggal menjepit hari 31 saat bulan diganti', (
    WidgetTester tester,
  ) async {
    // Tanggal awal 31 Januari 2027, supaya bulan berikutnya terlihat langsung.
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 1, 31),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await gulirKe(tester, find.text('Ubah data acara'));
    await tester.tap(find.text('Ubah data acara'));
    await tenang(tester);

    await tester.tap(find.text('31 Januari 2027'));
    await tenang(tester);

    expect(find.text('Pilih tanggal'), findsOneWidget);
    // Hari 31 sedang terpilih.
    expect(find.text('31'), findsWidgets);

    // Ganti bulan ke Februari: hari harus ikut jadi 28, tanpa assertion.
    await tester.tap(find.byType(DropdownButtonFormField<int>).at(1));
    await tenang(tester);
    await tester.tap(find.text('Februari').last);
    await tenang(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('28'), findsWidgets);
    expect(find.text('31'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Pilih'));
    await tenang(tester);

    // Tanggal terpilih memakai hari yang sudah dijepit.
    expect(find.text('28 Februari 2027'), findsOneWidget);
  });

  testWidgets('ganti kategori ke Katering tidak menurunkan DP', (
    WidgetTester tester,
  ) async {
    // Biaya katering 100 tamu x 1,1 x 10.000 = 1.100.000, di bawah DP.
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 100,
        hargaPerPorsi: 10000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(
        nama: 'Dekor Melati',
        kategoriId: 'dekorasi',
        biaya: 3000000,
        dp: 2000000,
      ),
    );

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');

    await tester.tap(find.text('Dekor Melati'));
    await tenang(tester);

    // Ganti kategori ke Katering: DP 2.000.000 tetap tertulis.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tenang(tester);
    await tester.tap(find.text('Katering').last);
    await tenang(tester);

    expect(find.text('2000000'), findsOneWidget);
    expect(find.text('DP tidak boleh lebih dari biaya.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );

    // Tombol Simpan tidak bisa ditekan, jadi baris basis data tetap lama.
    final List<Vendor> tersimpan = await AppDatabase.instance.ambilVendor();
    expect(tersimpan.single.kategoriId, 'dekorasi');
    expect(tersimpan.single.dp, 2000000);
  });

  testWidgets('ganti kategori ke Katering menyimpan gagal di lapisan data', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 100,
        hargaPerPorsi: 10000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(
        nama: 'Dekor Melati',
        kategoriId: 'dekorasi',
        biaya: 3000000,
        dp: 2000000,
      ),
    );
    final List<Vendor> sebelum = await AppDatabase.instance.ambilVendor();

    // Biaya katering 1.100.000, jadi DP 6.000.000 harus ditolak.
    await expectLater(
      AppDatabase.instance.simpanVendor(
        Vendor(
          id: sebelum.single.id,
          nama: 'Dekor Melati',
          kategoriId: 'katering',
          biaya: 0,
          dp: 6000000,
        ),
      ),
      throwsArgumentError,
    );

    final List<Vendor> sesudah = await AppDatabase.instance.ambilVendor();
    expect(sesudah.single.kategoriId, sebelum.single.kategoriId);
    expect(sesudah.single.dp, sebelum.single.dp);
  });

  testWidgets('tempel minus di DP tidak tersimpan sebagai angka positif', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah vendor'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama vendor'),
      'Gedung Asri',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tenang(tester);
    await tester.tap(find.text('Gedung').last);
    await tenang(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Biaya'), '5000000');
    await tester.pump();

    await tester.enterText(find.widgetWithText(TextField, 'DP'), '-50000');
    await tester.pump();

    expect(find.text('-50000'), findsOneWidget);
    expect(find.text('DP tidak boleh kurang dari Rp0.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );
    final List<Vendor> tersimpan = await AppDatabase.instance.ambilVendor();
    expect(tersimpan, isEmpty);
  });

  testWidgets('tempel 12,5 di biaya tidak menjadi 125', (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah vendor'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama vendor'),
      'Gedung Asri',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tenang(tester);
    await tester.tap(find.text('Gedung').last);
    await tenang(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Biaya'), '12,5');
    await tester.pump();

    expect(
      find.text('Biaya tidak boleh negatif dan harus angka bulat.'),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Simpan')).onPressed,
      isNull,
    );
    expect(await AppDatabase.instance.ambilVendor(), isEmpty);
  });

  testWidgets('pemisah ribuan titik diterima dan tersimpan benar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Vendor');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah vendor'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama vendor'),
      'Gedung Asri',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tenang(tester);
    await tester.tap(find.text('Gedung').last);
    await tenang(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Biaya'), '12.000');
    await tester.pump();

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);

    final List<Vendor> tersimpan = await AppDatabase.instance.ambilVendor();
    expect(tersimpan.single.biaya, 12000);
  });

  testWidgets('DP katering dari acara dipakai saat daftar vendor dibaca', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanAcara(
      Acara(
        totalAnggaran: 100000000,
        tanggalAcara: DateTime(2027, 6, 20),
        jumlahTamu: 300,
        hargaPerPorsi: 45000,
      ),
    );
    await AppDatabase.instance.simpanVendor(
      const Vendor(
        nama: 'Sari Rasa',
        kategoriId: 'katering',
        biaya: 14850000,
        dp: 1000000,
      ),
    );

    // Baris vendor diubah langsung, meniru sisa tulisan lama.
    final AppDatabase db = AppDatabase.instance;
    final dynamic terbuka = await db.database;
    await terbuka.rawUpdate(
      'UPDATE vendor SET biaya = 999 WHERE kategori_id = ?',
      <Object?>['katering'],
    );

    final List<Vendor> daftar = await db.ambilVendor();
    expect(daftar.single.biaya, 14850000);
    expect(daftar.single.dp, 1000000);
  });

  testWidgets('data acara menolak koma dan minus pada isian angka', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await tester.tap(find.text('Isi data acara'));
    await tenang(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Total anggaran'),
      '12,5',
    );
    await tester.pump();

    expect(
      find.text('Isi dengan angka bulat, tidak boleh negatif.'),
      findsOneWidget,
    );

    // Simpan tidak menyimpan nilai yang salah.
    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);
    final Acara acara = await AppDatabase.instance.ambilAcara();
    expect(acara.totalAnggaran, 0);
    expect(find.text('Data acara'), findsOneWidget);
  });

  testWidgets('form data acara terkunci selama menyimpan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await tester.tap(find.text('Isi data acara'));
    await tenang(tester);

    // Ganti ke basis data yang menahan penyimpanan.
    final _DatabaseTertunda tertunda = _DatabaseTertunda();
    AppDatabase.instance = tertunda;

    await tester.enterText(
      find.widgetWithText(TextField, 'Total anggaran'),
      '100000000',
    );
    await tester.pump();

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pump();

    // Selama menulis, tombol Simpan nonaktif dan layar tidak tertutup.
    expect(find.text('Menyimpan...'), findsOneWidget);
    expect(find.text('Data acara'), findsOneWidget);

    // Kembali tidak melakukan apa-apa, tanpa dialog buang.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Buang perubahan?'), findsNothing);
    expect(find.text('Data acara'), findsOneWidget);

    tertunda.lepaskan();
    await tenang(tester, bingkai: 20);

    expect(find.text('Data acara disimpan.'), findsOneWidget);
    final Acara acara = await AppDatabase.instance.ambilAcara();
    expect(acara.totalAnggaran, 100000000);
  });

  testWidgets('pemilih tanggal tidak terbuka selama menyimpan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await tester.tap(find.text('Isi data acara'));
    await tenang(tester);

    final _DatabaseTertunda tertunda = _DatabaseTertunda();
    AppDatabase.instance = tertunda;

    await tester.enterText(
      find.widgetWithText(TextField, 'Total anggaran'),
      '100000000',
    );
    await tester.pump();

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pump();

    expect(find.text('Menyimpan...'), findsOneWidget);

    // Ketuk field Tanggal acara: dialog tetap tidak terbuka.
    await tester.tap(find.text('Belum diisi'));
    await tenang(tester);
    expect(find.text('Pilih tanggal'), findsNothing);
    expect(find.text('Menyimpan...'), findsOneWidget);

    // Selesai menulis: form ditutup dan kembali ke Beranda.
    tertunda.lepaskan();
    await tenang(tester, bingkai: 20);

    expect(find.text('Menyimpan...'), findsNothing);
    expect(find.text('Data acara disimpan.'), findsOneWidget);
    final Acara acara = await AppDatabase.instance.ambilAcara();
    expect(acara.totalAnggaran, 100000000);
  });

  testWidgets('form kembali normal bila rute tertutup saat menyimpan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    await tester.tap(find.text('Isi data acara'));
    await tenang(tester);

    final _DatabaseTertunda tertunda = _DatabaseTertunda();
    AppDatabase.instance = tertunda;

    await tester.enterText(
      find.widgetWithText(TextField, 'Total anggaran'),
      '50000000',
    );
    await tester.pump();

    await gulirKe(tester, find.widgetWithText(FilledButton, 'Simpan'));
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pump();
    expect(find.text('Menyimpan...'), findsOneWidget);

    // Selama penyimpanan berjalan, dialog lain membuka rute di atas form dan
    // tetap terbuka sampai penulisan selesai.
    final BuildContext konteks = tester.element(find.text('Data acara'));
    showDialog<void>(
      context: konteks,
      builder: (BuildContext c) => const AlertDialog(title: Text('Rute lain')),
    );
    await tenang(tester);
    expect(find.text('Rute lain'), findsOneWidget);

    // Penulisan selesai saat form sudah bukan rute paling atas.
    tertunda.lepaskan();
    await tenang(tester, bingkai: 20);

    // Dialog di atas form ditutup; form harus tetap ada dengan status pulih.
    Navigator.of(konteks).pop();
    await tenang(tester);

    expect(find.text('Data acara'), findsOneWidget);
    expect(find.text('Menyimpan...'), findsNothing);
    expect(find.text('Simpan'), findsWidgets);

    // Kembali tidak tertahan selamanya: form bisa ditutup sekarang.
    await tester.binding.handlePopRoute();
    await tenang(tester);
    expect(find.text('Data acara'), findsNothing);
  });

  testWidgets('tab Tamu menghitung status kehadiran', (
    WidgetTester tester,
  ) async {
    await AppDatabase.instance.simpanTamu(
      const Tamu(nama: 'Wayan', status: StatusTamu.hadir),
    );
    await AppDatabase.instance.simpanTamu(const Tamu(nama: 'Made'));

    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Tamu');

    expect(find.text('Wayan'), findsOneWidget);
    expect(find.text('Made'), findsOneWidget);
    expect(
      find.text(
        'Jumlah tamu untuk katering diubah di Data acara. Daftar ini tidak '
        'mengubah jumlah porsi.',
      ),
      findsOneWidget,
    );
    // Satu Hadir, satu Menunggu, nol Tidak hadir.
    expect(find.text('Hadir'), findsNWidgets(2));
    expect(find.text('Menunggu'), findsNWidgets(2));
    expect(find.text('Tidak hadir'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('tambah tamu lewat lembar bawah', (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);
    await bukaTab(tester, 'Tamu');

    expect(find.text('Belum ada tamu'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah tamu'));
    await tenang(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);
    expect(find.text('Nama tamu wajib diisi.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Nama tamu'), 'Ketut');
    await tester.tap(find.text('Hadir').last);
    await tenang(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tenang(tester);

    expect(find.text('Tamu disimpan.'), findsOneWidget);
    expect(find.text('Ketut'), findsOneWidget);
    final List<Tamu> tersimpan = await AppDatabase.instance.ambilTamu();
    expect(tersimpan.single.nama, 'Ketut');
    expect(tersimpan.single.status, StatusTamu.hadir);
  });

  testWidgets('hanya enam warna terkunci yang dipakai tema', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AplikasiAnggaran());
    await tenang(tester);

    final ThemeData tema = Theme.of(
      tester.element(find.byType(NavigationBar)),
    );
    expect(tema.scaffoldBackgroundColor, AppTheme.latar);
    expect(tema.colorScheme.primary, AppTheme.aksen);
    expect(tema.colorScheme.error, AppTheme.bahaya);
    expect(tema.cardTheme.color, AppTheme.kartu);
    // Ukuran isi 16 dan label 14 sesuai DESAIN, huruf dari sistem.
    expect(tema.textTheme.bodyLarge?.fontSize, AppTheme.isi);
    expect(tema.textTheme.bodySmall?.fontSize, AppTheme.label);
  });
}
