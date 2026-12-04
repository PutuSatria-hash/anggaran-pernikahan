/// Status konfirmasi kehadiran tamu.
enum StatusTamu {
  menunggu('menunggu', 'Menunggu'),
  hadir('hadir', 'Hadir'),
  tidakHadir('tidak_hadir', 'Tidak hadir');

  const StatusTamu(this.nilai, this.label);

  /// Nilai yang disimpan di basis data.
  final String nilai;

  /// Label bahasa Indonesia.
  final String label;

  static StatusTamu dariNilai(String? nilai) {
    for (final StatusTamu status in StatusTamu.values) {
      if (status.nilai == nilai) {
        return status;
      }
    }
    return StatusTamu.menunggu;
  }
}

/// Satu tamu undangan.
class Tamu {
  const Tamu({this.id, required this.nama, this.status = StatusTamu.menunggu});

  final int? id;
  final String nama;
  final StatusTamu status;

  factory Tamu.fromMap(Map<String, Object?> map) {
    return Tamu(
      id: map['id'] as int?,
      nama: (map['nama'] as String?) ?? '',
      status: StatusTamu.dariNilai(map['status'] as String?),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'nama': nama,
      'status': status.nilai,
    };
  }

  Tamu copyWith({int? id, String? nama, StatusTamu? status}) {
    return Tamu(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      status: status ?? this.status,
    );
  }
}
