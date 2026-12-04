import '../logic/anggaran_rumus.dart';

/// Data acara. Satu baris saja, id selalu 1.
class Acara {
  const Acara({
    required this.totalAnggaran,
    required this.tanggalAcara,
    required this.jumlahTamu,
    required this.hargaPerPorsi,
  });

  const Acara.kosong()
    : totalAnggaran = 0,
      tanggalAcara = null,
      jumlahTamu = 0,
      hargaPerPorsi = 0;

  final int totalAnggaran;
  final DateTime? tanggalAcara;
  final int jumlahTamu;
  final int hargaPerPorsi;

  bool get kosong => totalAnggaran == 0 && tanggalAcara == null;

  int get porsiKatering => hitungPorsiKatering(jumlahTamu);

  int get biayaKatering => hitungBiayaKatering(jumlahTamu, hargaPerPorsi);

  DateTime? get tanggalPelunasan => hitungTanggalPelunasan(tanggalAcara);

  static const int idBaris = 1;

  factory Acara.fromMap(Map<String, Object?> map) {
    return Acara(
      totalAnggaran: (map['total_anggaran'] as int?) ?? 0,
      tanggalAcara: dariIsoTanggal(map['tanggal_acara'] as String?),
      jumlahTamu: (map['jumlah_tamu'] as int?) ?? 0,
      hargaPerPorsi: (map['harga_per_porsi'] as int?) ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': idBaris,
      'total_anggaran': totalAnggaran,
      'tanggal_acara': keIsoTanggal(tanggalAcara),
      'jumlah_tamu': jumlahTamu,
      'harga_per_porsi': hargaPerPorsi,
    };
  }

  Acara copyWith({
    int? totalAnggaran,
    DateTime? tanggalAcara,
    bool hapusTanggal = false,
    int? jumlahTamu,
    int? hargaPerPorsi,
  }) {
    return Acara(
      totalAnggaran: totalAnggaran ?? this.totalAnggaran,
      tanggalAcara: hapusTanggal ? null : (tanggalAcara ?? this.tanggalAcara),
      jumlahTamu: jumlahTamu ?? this.jumlahTamu,
      hargaPerPorsi: hargaPerPorsi ?? this.hargaPerPorsi,
    );
  }
}
