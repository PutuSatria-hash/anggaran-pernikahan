/// Vendor pernikahan beserta DP dan status pelunasannya.
class Vendor {
  const Vendor({
    this.id,
    required this.nama,
    required this.kategoriId,
    required this.biaya,
    this.dp = 0,
    this.dpLunas = false,
    this.pelunasanLunas = false,
  });

  final int? id;
  final String nama;
  final String kategoriId;
  final int biaya;
  final int dp;
  final bool dpLunas;
  final bool pelunasanLunas;

  bool get katering => kategoriId == 'katering';

  /// Nominal pelunasan selalu biaya dikurangi DP.
  int get pelunasan => biaya - dp;

  factory Vendor.fromMap(Map<String, Object?> map) {
    return Vendor(
      id: map['id'] as int?,
      nama: (map['nama'] as String?) ?? '',
      kategoriId: (map['kategori_id'] as String?) ?? '',
      biaya: (map['biaya'] as int?) ?? 0,
      dp: (map['dp'] as int?) ?? 0,
      dpLunas: ((map['dp_lunas'] as int?) ?? 0) == 1,
      pelunasanLunas: ((map['pelunasan_lunas'] as int?) ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'nama': nama,
      'kategori_id': kategoriId,
      'biaya': biaya,
      'dp': dp,
      'dp_lunas': dpLunas ? 1 : 0,
      'pelunasan_lunas': pelunasanLunas ? 1 : 0,
    };
  }

  Vendor copyWith({
    int? id,
    String? nama,
    String? kategoriId,
    int? biaya,
    int? dp,
    bool? dpLunas,
    bool? pelunasanLunas,
  }) {
    return Vendor(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategoriId: kategoriId ?? this.kategoriId,
      biaya: biaya ?? this.biaya,
      dp: dp ?? this.dp,
      dpLunas: dpLunas ?? this.dpLunas,
      pelunasanLunas: pelunasanLunas ?? this.pelunasanLunas,
    );
  }
}
