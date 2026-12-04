import '../logic/anggaran_rumus.dart';
import 'acara.dart';
import 'kategori.dart';
import 'vendor.dart';

/// Ringkasan satu kategori: alokasi, biaya, dan sisanya.
class RingkasanKategori {
  const RingkasanKategori({
    required this.kategori,
    required this.alokasi,
    required this.biaya,
  });

  final Kategori kategori;
  final int alokasi;
  final int biaya;

  /// Sisa bisa negatif dan tetap ditampilkan bersama peringatan.
  int get sisa => hitungSisa(alokasi, biaya);

  bool get peringatan => peringatanKategori(biaya, alokasi);
}

/// Ringkasan seluruh anggaran, dihitung dari data acara dan vendor.
class RingkasanAnggaran {
  const RingkasanAnggaran({
    required this.kategori,
    required this.alokasi,
    required this.totalBiaya,
    required this.porsiKatering,
    required this.hargaPerPorsi,
  });

  final List<RingkasanKategori> kategori;
  final Map<String, int> alokasi;
  final int totalBiaya;
  final int porsiKatering;
  final int hargaPerPorsi;

  int get totalAnggaran => alokasi.values.fold(0, (int a, int b) => a + b);

  int get sisaTotal => totalAnggaran - totalBiaya;

  bool get melebihiTotal => peringatanTotal(totalBiaya, totalAnggaran);

  static RingkasanAnggaran hitung({
    required Acara acara,
    required List<Kategori> kategori,
    required List<Vendor> vendor,
  }) {
    final Map<String, int> alokasi = hitungAlokasi(acara.totalAnggaran);
    final Map<String, int> biayaPerKategori = <String, int>{};
    for (final Vendor v in vendor) {
      biayaPerKategori[v.kategoriId] =
          (biayaPerKategori[v.kategoriId] ?? 0) + v.biaya;
    }
    // Katering selalu dari rumus, bukan dari jumlah biaya vendor.
    biayaPerKategori[kategoriKateringId] = acara.biayaKatering;

    final List<RingkasanKategori> daftar = <RingkasanKategori>[];
    for (final Kategori k in kategori) {
      daftar.add(
        RingkasanKategori(
          kategori: k,
          alokasi: alokasi[k.id] ?? 0,
          biaya: biayaPerKategori[k.id] ?? 0,
        ),
      );
    }
    final int total = daftar.fold(0, (int a, RingkasanKategori r) => a + r.biaya);
    return RingkasanAnggaran(
      kategori: daftar,
      alokasi: alokasi,
      totalBiaya: total,
      porsiKatering: acara.porsiKatering,
      hargaPerPorsi: acara.hargaPerPorsi,
    );
  }
}
