/// Satu baris kategori anggaran. Enam baris dibuat saat basis data dibuat.
class Kategori {
  const Kategori({
    required this.id,
    required this.nama,
    required this.persen,
    required this.urutan,
  });

  final String id;
  final String nama;
  final int persen;
  final int urutan;

  factory Kategori.fromMap(Map<String, Object?> map) {
    return Kategori(
      id: map['id'] as String,
      nama: map['nama'] as String,
      persen: (map['persen'] as int?) ?? 0,
      urutan: (map['urutan'] as int?) ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'nama': nama,
      'persen': persen,
      'urutan': urutan,
    };
  }
}
