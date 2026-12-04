import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Mengukur lebar teks dengan skala huruf perangkat.
double _lebarTeks(BuildContext context, String teks, TextStyle gaya) {
  final TextPainter painter = TextPainter(
    text: TextSpan(text: teks, style: gaya),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final double hasil = painter.width;
  painter.dispose();
  return hasil;
}

/// Kartu putih dengan sudut membulat dan tepi tipis.
class KartuBagian extends StatelessWidget {
  const KartuBagian({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.garisBahaya = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Tepi kiri 4 dp warna bahaya untuk kartu yang memuat peringatan.
  final bool garisBahaya;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.kartu,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.garis),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Container(
          decoration: garisBahaya
              ? const BoxDecoration(
                  border: Border(
                    left: BorderSide(color: AppTheme.bahaya, width: 4),
                  ),
                )
              : null,
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Judul bagian di atas kelompok kartu.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key, this.aksi});

  final String teks;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(teks, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?aksi,
        ],
      ),
    );
  }
}

/// Baris label di kiri dan nilai di kanan.
///
/// Bila angka tidak muat berdampingan (misalnya teks diperbesar), angka turun
/// ke baris bawah dan rata kiri. Angka tidak pernah dipotong atau diberi elipsis.
class BarisNilai extends StatelessWidget {
  const BarisNilai({
    super.key,
    required this.label,
    required this.nilai,
    this.warna,
    this.tebal = false,
    this.ukuran = AppTheme.isi,
    this.gayaLabel,
    this.tambahan,
  });

  final String label;
  final String nilai;
  final Color? warna;
  final bool tebal;
  final double ukuran;
  final TextStyle? gayaLabel;

  /// Widget tambahan di bawah angka, misalnya chip status.
  final Widget? tambahan;

  @override
  Widget build(BuildContext context) {
    final TextStyle gayaAngka = AppTheme.uang(
      ukuran: ukuran,
      warna: warna ?? AppTheme.teks,
      tebal: tebal ? FontWeight.w700 : FontWeight.w500,
    );
    final TextStyle gayaLabelTeks =
        gayaLabel ??
        const TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints batas) {
        const double jarak = 12;
        final double lebarLabel = _lebarTeks(context, label, gayaLabelTeks);
        final double lebarAngka = _lebarTeks(context, nilai, gayaAngka);
        final bool muat = lebarLabel + jarak + lebarAngka <= batas.maxWidth;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: muat
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: Text(label, style: gayaLabelTeks)),
                    const SizedBox(width: jarak),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(nilai, style: gayaAngka, softWrap: false),
                        ?tambahan,
                      ],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: gayaLabelTeks),
                    const SizedBox(height: 2),
                    Text(nilai, style: gayaAngka),
                    ?tambahan,
                  ],
                ),
        );
      },
    );
  }
}

/// Peringatan berupa kalimat dengan ikon, bukan warna saja.
class KalimatPeringatan extends StatelessWidget {
  const KalimatPeringatan(this.teks, {super.key, this.liveRegion = false});

  final String teks;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final Widget isi = Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: AppTheme.bahaya,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(
                fontSize: AppTheme.label,
                height: 1.35,
                color: AppTheme.bahaya,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
    if (!liveRegion) {
      return isi;
    }
    return Semantics(liveRegion: true, child: isi);
  }
}

/// Keterangan biasa dengan ikon info.
class KalimatInfo extends StatelessWidget {
  const KalimatInfo(this.teks, {super.key, this.warna = AppTheme.aksen});

  final String teks;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.info_outline, size: 20, color: warna),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: AppTheme.label,
              height: 1.35,
              color: AppTheme.teksSekunder,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu info berwarna aksen.
class KartuInfo extends StatelessWidget {
  const KartuInfo(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return KartuBagian(child: KalimatInfo(teks));
  }
}

/// Tampilan saat data masih dimuat.
class TampilanMemuat extends StatelessWidget {
  const TampilanMemuat({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(color: AppTheme.aksen),
          SizedBox(height: 16),
          Text(
            'Memuat data…',
            style: TextStyle(fontSize: AppTheme.isi, color: AppTheme.teksSekunder),
          ),
        ],
      ),
    );
  }
}

/// Tampilan saat data gagal dimuat.
class TampilanGagal extends StatelessWidget {
  const TampilanGagal({super.key, required this.ulangi});

  final Future<void> Function() ulangi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.error_outline, size: 40, color: AppTheme.bahaya),
            const SizedBox(height: 12),
            const Text(
              'Data gagal dimuat. Coba lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: AppTheme.isi, color: AppTheme.teks),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                ulangi();
              },
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keadaan kosong rata tengah dengan ikon besar.
class TampilanKosong extends StatelessWidget {
  const TampilanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    required this.keterangan,
    this.aksi,
  });

  final IconData ikon;
  final String judul;
  final String keterangan;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(ikon, size: 48, color: AppTheme.aksen),
        const SizedBox(height: 16),
        Text(
          judul,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          keterangan,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: AppTheme.label,
            height: 1.4,
            color: AppTheme.teksSekunder,
          ),
        ),
        ?aksi,
      ],
    );
  }
}

/// Chip status berteks dengan ikon. Warna hanya penegas.
class ChipStatus extends StatelessWidget {
  const ChipStatus({super.key, required this.label, required this.lunas});

  final String label;
  final bool lunas;

  @override
  Widget build(BuildContext context) {
    final Color warna = lunas ? AppTheme.aman : AppTheme.teksSekunder;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          lunas ? Icons.check_circle : Icons.schedule,
          size: 16,
          color: warna,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: AppTheme.label,
            color: warna,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Chip persen bergaris aksen.
class ChipPersen extends StatelessWidget {
  const ChipPersen(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.aksen),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: AppTheme.label,
          fontWeight: FontWeight.w600,
          color: AppTheme.aksen,
        ),
      ),
    );
  }
}

/// Ikon status tamu.
IconData ikonStatusTamu(String nilai) {
  switch (nilai) {
    case 'hadir':
      return Icons.check_circle;
    case 'tidak_hadir':
      return Icons.cancel;
    case 'menunggu':
    default:
      return Icons.schedule;
  }
}

/// Warna teks status tamu.
Color warnaStatusTamu(String nilai) {
  switch (nilai) {
    case 'hadir':
      return AppTheme.aman;
    case 'tidak_hadir':
      return AppTheme.bahaya;
    case 'menunggu':
    default:
      return AppTheme.aksen;
  }
}

/// Tampilkan pesan singkat tiga detik.
void pesanSingkat(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(teks),
        duration: const Duration(seconds: 3),
      ),
    );
}
