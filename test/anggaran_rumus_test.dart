import 'package:anggaran_pernikahan/logic/anggaran_rumus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Contoh wajib SPEC', () {
    test('100.000.000 menghasilkan alokasi katering 40.000.000', () {
      expect(hitungAlokasi(100000000)['katering'], 40000000);
    });

    test('300 tamu dan 45.000 menghasilkan 330 porsi dan 14.850.000', () {
      expect(hitungPorsiKatering(300), 330);
      expect(hitungBiayaKatering(300, 45000), 14850000);
    });

    test('1 tamu 2 porsi, 10 tamu 11 porsi, 0 tamu 0 porsi', () {
      expect(hitungPorsiKatering(1), 2);
      expect(hitungPorsiKatering(10), 11);
      expect(hitungPorsiKatering(0), 0);
    });

    test('dekorasi 12.000.000 lawan alokasi 10.000.000 memunculkan peringatan',
        () {
      expect(peringatanKategori(12000000, 10000000), isTrue);
    });

    test('biaya sama dengan alokasi tidak memunculkan peringatan', () {
      expect(peringatanKategori(10000000, 10000000), isFalse);
    });

    test('total biaya di atas total anggaran memunculkan peringatan', () {
      expect(peringatanTotal(100000001, 100000000), isTrue);
      expect(peringatanTotal(100000000, 100000000), isFalse);
    });

    test('20 Juni 2027 menjadi batas pelunasan 6 Juni 2027', () {
      final DateTime? batas = hitungTanggalPelunasan(DateTime(2027, 6, 20));
      expect(batas, DateTime(2027, 6, 6));
      expect(formatTanggal(batas), '6 Juni 2027');
    });

    test('selisih pembulatan alokasi masuk ke Lain-lain', () {
      final Map<String, int> alokasi = hitungAlokasi(1000001);
      final int jumlah = alokasi.values.fold(0, (int a, int b) => a + b);
      expect(jumlah, 1000001);
      // Lima kategori membulat ke bawah 1 rupiah, selisihnya 1 masuk Lain-lain.
      expect(alokasi['lain'], 100001);
    });

    test('pelunasan = biaya - DP', () {
      expect(hitungPelunasan(14850000, 5000000), 9850000);
    });

    test('terlambat hanya sesudah tanggal batas, bukan pada tanggal itu', () {
      final DateTime batas = DateTime(2027, 6, 6);
      expect(
        terlambatPelunasan(
          tanggalBatas: batas,
          lunas: false,
          hariIni: DateTime(2027, 6, 6),
        ),
        isFalse,
      );
      expect(
        terlambatPelunasan(
          tanggalBatas: batas,
          lunas: false,
          hariIni: DateTime(2027, 6, 7),
        ),
        isTrue,
      );
      expect(
        terlambatPelunasan(
          tanggalBatas: batas,
          lunas: true,
          hariIni: DateTime(2027, 7, 1),
        ),
        isFalse,
      );
      expect(
        terlambatPelunasan(
          tanggalBatas: null,
          lunas: false,
          hariIni: DateTime(2027, 7, 1),
        ),
        isFalse,
      );
    });
  });

  group('Rumus pendukung', () {
    test('enam kategori dengan total persen 100', () {
      expect(kategoriRumus.length, 6);
      expect(
        kategoriRumus.fold(0, (int a, KategoriRumus k) => a + k.persen),
        100,
      );
      expect(kategoriRumus.first.id, 'katering');
      expect(kategoriRumus.last.id, 'lain');
    });

    test('alokasi 100.000.000 lengkap dan seimbang', () {
      final Map<String, int> alokasi = hitungAlokasi(100000000);
      expect(alokasi['katering'], 40000000);
      expect(alokasi['gedung'], 20000000);
      expect(alokasi['dekorasi'], 10000000);
      expect(alokasi['busana'], 10000000);
      expect(alokasi['dokumentasi'], 10000000);
      expect(alokasi['lain'], 10000000);
      expect(alokasi.values.fold(0, (int a, int b) => a + b), 100000000);
    });

    test('anggaran nol menghasilkan semua alokasi nol', () {
      final Map<String, int> alokasi = hitungAlokasi(0);
      for (final KategoriRumus k in kategoriRumus) {
        expect(alokasi[k.id], 0);
      }
    });

    test('format rupiah tanpa desimal dan negatif memakai tanda minus', () {
      expect(formatRupiah(100000000), 'Rp100.000.000');
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(-10000), '-Rp10.000');
      expect(formatRupiah(999), 'Rp999');
      expect(formatRupiah(1500), 'Rp1.500');
    });

    test('format tanggal memakai nama bulan Indonesia tanpa jam', () {
      expect(formatTanggal(DateTime(2027, 6, 20, 15, 30)), '20 Juni 2027');
      expect(formatTanggal(DateTime(2027, 1, 1)), '1 Januari 2027');
      expect(formatTanggal(null), '');
    });

    test('tanggal bolak-balik lewat YYYY-MM-DD', () {
      expect(keIsoTanggal(DateTime(2027, 6, 6)), '2027-06-06');
      expect(dariIsoTanggal('2027-06-06'), DateTime(2027, 6, 6));
      expect(dariIsoTanggal(null), isNull);
      expect(dariIsoTanggal(''), isNull);
    });

    test('batas pelunasan melewati awal bulan dan tahun', () {
      expect(hitungTanggalPelunasan(DateTime(2027, 1, 5)), DateTime(2026, 12, 22));
      expect(hitungTanggalPelunasan(null), isNull);
    });

    test('batas pelunasan memakai 14 hari kalender, bukan 14 kali 24 jam', () {
      // Melewati pergantian waktu musim panas di belahan utara.
      final DateTime batas = hitungTanggalPelunasan(DateTime(2027, 3, 20))!;
      // Dibandingkan per komponen tanggal, bukan objek waktu.
      expect(batas.year, 2027);
      expect(batas.month, 3);
      expect(batas.day, 6);
      expect(batas.hour, 0);
      expect(batas.minute, 0);
      expect(
        batas,
        DateTime(
          DateTime(2027, 3, 20).year,
          DateTime(2027, 3, 20).month,
          DateTime(2027, 3, 20).day - 14,
        ),
      );
      // 6 Maret belum terlambat, 7 Maret sudah.
      expect(
        terlambatPelunasan(
          tanggalBatas: batas,
          lunas: false,
          hariIni: DateTime(2027, 3, 6),
        ),
        isFalse,
      );
      expect(
        terlambatPelunasan(
          tanggalBatas: batas,
          lunas: false,
          hariIni: DateTime(2027, 3, 7),
        ),
        isTrue,
      );
    });

    test('batas pelunasan 20 Juni 2027 tetap 6 Juni 2027', () {
      final DateTime batas = hitungTanggalPelunasan(DateTime(2027, 6, 20))!;
      expect(batas.year, 2027);
      expect(batas.month, 6);
      expect(batas.day, 6);
      expect(batas.hour, 0);
    });
  });

  group('Pembacaan isian angka', () {
    test('kosong dibaca 0 tanpa error', () {
      expect(bacaAngka(''), 0);
      expect(bacaAngka('   '), 0);
    });

    test('angka polos sah', () {
      expect(bacaAngka('45000'), 45000);
      expect(bacaAngka('0'), 0);
    });

    test('pemisah ribuan titik sah', () {
      expect(bacaAngka('12.000'), 12000);
      expect(bacaAngka('1.100.000'), 1100000);
      expect(bacaAngka('100.000.000'), 100000000);
    });

    test('tanda minus tidak dibuang diam-diam', () {
      expect(bacaAngka('-50000'), isNull);
      expect(bacaAngka('-5'), isNull);
      expect(isianBertandaMinus('-50000'), isTrue);
      expect(isianBertandaMinus('50000'), isFalse);
    });

    test('koma dan huruf tidak dibuang lalu disimpan', () {
      expect(bacaAngka('12,5'), isNull);
      expect(bacaAngka('12.5'), isNull);
      expect(bacaAngka('abc'), isNull);
      expect(bacaAngka('12rb'), isNull);
      expect(bacaAngka('1.10'), isNull);
      expect(bacaAngka('.500'), isNull);
    });
  });
}
