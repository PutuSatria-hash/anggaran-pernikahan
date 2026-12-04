/// Rumus murni anggaran pernikahan.
///
/// Berkas ini tidak boleh memakai Flutter maupun basis data, supaya bisa diuji
/// tanpa membuka apa pun.
library;

/// Id kategori katering. Biayanya selalu dari rumus porsi, bukan dari vendor.
const String kategoriKateringId = 'katering';

/// Id kategori tempat selisih pembulatan alokasi ditambahkan.
const String kategoriLainId = 'lain';

/// Definisi satu kategori anggaran.
class KategoriRumus {
  const KategoriRumus({
    required this.id,
    required this.nama,
    required this.persen,
  });

  final String id;
  final String nama;
  final int persen;
}

/// Enam kategori tetap. Persen diambil dari total anggaran.
const List<KategoriRumus> kategoriRumus = <KategoriRumus>[
  KategoriRumus(id: 'katering', nama: 'Katering', persen: 40),
  KategoriRumus(id: 'gedung', nama: 'Gedung', persen: 20),
  KategoriRumus(id: 'dekorasi', nama: 'Dekorasi', persen: 10),
  KategoriRumus(id: 'busana', nama: 'Busana', persen: 10),
  KategoriRumus(id: 'dokumentasi', nama: 'Dokumentasi', persen: 10),
  KategoriRumus(id: 'lain', nama: 'Lain-lain', persen: 10),
];

const List<String> namaBulan = <String>[
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Jumlah porsi katering: pembulatan ke atas dari jumlah tamu x 1,1.
int hitungPorsiKatering(int jumlahTamu) {
  if (jumlahTamu <= 0) {
    return 0;
  }
  return (jumlahTamu * 11 + 9) ~/ 10;
}

/// Biaya katering: jumlah porsi x harga per porsi.
int hitungBiayaKatering(int jumlahTamu, int hargaPerPorsi) {
  return hitungPorsiKatering(jumlahTamu) * hargaPerPorsi;
}

/// Alokasi tiap kategori. Pembagian bilangan bulat, selisih pembulatan
/// ditambahkan ke Lain-lain supaya jumlahnya sama dengan total anggaran.
Map<String, int> hitungAlokasi(int totalAnggaran) {
  final Map<String, int> hasil = <String, int>{};
  var jumlah = 0;
  for (final KategoriRumus kategori in kategoriRumus) {
    final int nilai = totalAnggaran * kategori.persen ~/ 100;
    hasil[kategori.id] = nilai;
    jumlah += nilai;
  }
  final int selisih = totalAnggaran - jumlah;
  hasil[kategoriLainId] = hasil[kategoriLainId]! + selisih;
  return hasil;
}

/// Nominal pelunasan: biaya dikurangi DP.
int hitungPelunasan(int biaya, int dp) {
  return biaya - dp;
}

/// Tanggal paling lambat pelunasan: tanggal acara dikurangi 14 hari kalender.
///
/// Memakai hitungan komponen tanggal, bukan 14 kali 24 jam, sehingga zona
/// dengan pergantian waktu musim panas tetap menghasilkan tengah malam dan
/// tanggal kalender yang sama.
DateTime? hitungTanggalPelunasan(DateTime? tanggalAcara) {
  if (tanggalAcara == null) {
    return null;
  }
  return DateTime(tanggalAcara.year, tanggalAcara.month, tanggalAcara.day - 14);
}

/// Terlambat hanya bila hari ini sesudah tanggal batas dan belum lunas.
/// Pada tanggal batas itu sendiri belum terlambat.
bool terlambatPelunasan({
  required DateTime? tanggalBatas,
  required bool lunas,
  required DateTime hariIni,
}) {
  if (lunas || tanggalBatas == null) {
    return false;
  }
  final DateTime batas = DateTime(
    tanggalBatas.year,
    tanggalBatas.month,
    tanggalBatas.day,
  );
  final DateTime hari = DateTime(hariIni.year, hariIni.month, hariIni.day);
  return hari.isAfter(batas);
}

/// Peringatan bila biaya satu kategori melebihi alokasinya.
/// Sama dengan alokasi bukan peringatan.
bool peringatanKategori(int biaya, int alokasi) {
  return biaya > alokasi;
}

/// Peringatan bila seluruh biaya melebihi total anggaran.
/// Sama dengan total bukan peringatan.
bool peringatanTotal(int totalBiaya, int totalAnggaran) {
  return totalBiaya > totalAnggaran;
}

/// Sisa kategori: alokasi dikurangi biaya. Boleh negatif.
int hitungSisa(int alokasi, int biaya) {
  return alokasi - biaya;
}

/// Uang tanpa desimal: `Rp100.000.000`, negatif `-Rp10.000`.
String formatRupiah(int nilai) {
  final bool negatif = nilai < 0;
  final String digit = nilai.abs().toString();
  final StringBuffer buf = StringBuffer();
  for (var i = 0; i < digit.length; i++) {
    final int sisa = digit.length - i;
    buf.write(digit[i]);
    if (sisa > 1 && sisa % 3 == 1) {
      buf.write('.');
    }
  }
  return '${negatif ? '-' : ''}Rp$buf';
}

/// Tanggal Indonesia tanpa mengikuti bahasa HP: `20 Juni 2027`.
String formatTanggal(DateTime? tanggal) {
  if (tanggal == null) {
    return '';
  }
  return '${tanggal.day} ${namaBulan[tanggal.month - 1]} ${tanggal.year}';
}

/// Tanggal disimpan sebagai `YYYY-MM-DD` atau kosong.
String? keIsoTanggal(DateTime? tanggal) {
  if (tanggal == null) {
    return null;
  }
  final String bulan = tanggal.month.toString().padLeft(2, '0');
  final String hari = tanggal.day.toString().padLeft(2, '0');
  return '${tanggal.year}-$bulan-$hari';
}

/// Membaca tanggal `YYYY-MM-DD` atau kosong.
DateTime? dariIsoTanggal(String? teks) {
  if (teks == null || teks.isEmpty) {
    return null;
  }
  final List<String> bagian = teks.split('-');
  if (bagian.length != 3) {
    return null;
  }
  final int? tahun = int.tryParse(bagian[0]);
  final int? bulan = int.tryParse(bagian[1]);
  final int? hari = int.tryParse(bagian[2]);
  if (tahun == null || bulan == null || hari == null) {
    return null;
  }
  return DateTime(tahun, bulan, hari);
}

/// Membaca isian angka dari pengguna tanpa membuang apa pun diam-diam.
///
/// Teks kosong dibaca 0. Angka sah hanya angka polos (`45000`) atau pemisah
/// ribuan Indonesia dengan titik setelah digit pertama (`12.000`, `1.100.000`).
/// Selain itu hasilnya null, supaya pemanggil menampilkan kesalahan dan tidak
/// menyimpan nilai yang salah. Tanda minus dan koma tidak pernah dibuang.
int? bacaAngka(String teks) {
  final String bersih = teks.trim();
  if (bersih.isEmpty) {
    return 0;
  }
  final RegExp polos = RegExp(r'^[0-9]+$');
  final RegExp ribuan = RegExp(r'^[1-9][0-9]{0,2}(\.[0-9]{3})+$');
  if (polos.hasMatch(bersih)) {
    return int.tryParse(bersih);
  }
  if (ribuan.hasMatch(bersih)) {
    return int.tryParse(bersih.replaceAll('.', ''));
  }
  return null;
}

/// Isian bertanda minus, untuk memilih kalimat kesalahan DP.
bool isianBertandaMinus(String teks) {
  return teks.trim().startsWith('-');
}
