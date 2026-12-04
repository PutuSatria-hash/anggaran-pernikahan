import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../logic/anggaran_rumus.dart';
import '../models/acara.dart';
import '../models/kategori.dart';
import '../models/ringkasan.dart';
import '../models/vendor.dart';
import '../theme/app_theme.dart';
import '../widgets/komponen.dart';
import 'data_acara_page.dart';

/// Tab Beranda: total anggaran, sisa total, dan ringkasan enam kategori.
class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key, required this.onPindahTab});

  /// Dipakai saat ringkasan kategori diketuk: pindah ke tab Anggaran.
  final void Function(int indeks) onPindahTab;

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  Acara? _acara;
  RingkasanAnggaran? _ringkasan;
  bool _memuat = true;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    versiData.addListener(_muatUlang);
    _muat();
  }

  @override
  void dispose() {
    versiData.removeListener(_muatUlang);
    super.dispose();
  }

  void _muatUlang() {
    _muat();
  }

  Future<void> _muat() async {
    try {
      final AppDatabase db = AppDatabase.instance;
      final Acara acara = await db.ambilAcara();
      final List<Kategori> kategori = await db.ambilKategori();
      final List<Vendor> vendor = await db.ambilVendor();
      if (!mounted) {
        return;
      }
      setState(() {
        _acara = acara;
        _ringkasan = RingkasanAnggaran.hitung(
          acara: acara,
          kategori: kategori,
          vendor: vendor,
        );
        _memuat = false;
        _gagal = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _memuat = false;
        _gagal = true;
      });
    }
  }

  Future<void> _bukaDataAcara() async {
    final bool? tersimpan = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (BuildContext c) => const DataAcaraPage()),
    );
    if (!mounted) {
      return;
    }
    await _muat();
    if (!mounted) {
      return;
    }
    if (tersimpan == true) {
      pesanSingkat(context, 'Data acara disimpan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.latar,
      appBar: AppBar(title: const Text('Anggaran Pernikahan')),
      body: _isi(),
    );
  }

  Widget _isi() {
    if (_memuat) {
      return const TampilanMemuat();
    }
    if (_gagal || _acara == null || _ringkasan == null) {
      return TampilanGagal(ulangi: _muat);
    }
    final Acara acara = _acara!;
    final RingkasanAnggaran ringkasan = _ringkasan!;
    return acara.kosong
        ? _keadaanKosong()
        : _keadaanNormal(acara, ringkasan);
  }

  Widget _keadaanKosong() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: <Widget>[
        KartuBagian(
          padding: const EdgeInsets.all(20),
          child: TampilanKosong(
            ikon: Icons.event_note,
            judul: 'Belum ada data acara',
            keterangan:
                'Isi total anggaran dan tanggal acara agar alokasi enam '
                'kategori bisa dihitung.',
            aksi: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: FilledButton(
                onPressed: _bukaDataAcara,
                child: const Text('Isi data acara'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _keadaanNormal(Acara acara, RingkasanAnggaran ringkasan) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: <Widget>[
        KartuBagian(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Total anggaran',
                style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(acara.totalAnggaran),
                style: AppTheme.uang(
                  ukuran: AppTheme.angkaBesar,
                  warna: AppTheme.teks,
                  tebal: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              BarisNilai(
                label: 'Tanggal acara',
                nilai: acara.tanggalAcara == null
                    ? 'Belum diisi'
                    : formatTanggal(acara.tanggalAcara),
                warna: acara.tanggalAcara == null
                    ? AppTheme.teksSekunder
                    : AppTheme.teks,
              ),
              if (acara.totalAnggaran == 0)
                const KalimatPeringatan('Total anggaran belum diisi.'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        KartuBagian(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Sisa total',
                style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(ringkasan.sisaTotal),
                style: AppTheme.uang(
                  ukuran: AppTheme.angkaBesar,
                  warna: ringkasan.sisaTotal < 0 ? AppTheme.bahaya : AppTheme.teks,
                  tebal: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              BarisNilai(
                label: 'Terpakai',
                nilai: formatRupiah(ringkasan.totalBiaya),
                ukuran: AppTheme.label,
              ),
            ],
          ),
        ),
        if (ringkasan.melebihiTotal) ...<Widget>[
          const SizedBox(height: 12),
          KartuBagian(
            garisBahaya: true,
            child: Padding(
              padding: EdgeInsets.zero,
              child: Semantics(
                liveRegion: true,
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
                        'Jumlah seluruh biaya '
                        '${formatRupiah(ringkasan.totalBiaya)} melebihi total '
                        'anggaran ${formatRupiah(ringkasan.totalAnggaran)}.',
                        style: const TextStyle(
                          fontSize: AppTheme.label,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.bahaya,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const JudulBagian('Sisa per kategori'),
        KartuBagian(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: InkWell(
            onTap: () {
              widget.onPindahTab(1);
            },
            child: Column(
              children: <Widget>[
                for (var i = 0; i < ringkasan.kategori.length; i++) ...<Widget>[
                  if (i > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: _barisRingkasan(ringkasan.kategori[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: _bukaDataAcara,
          icon: const Icon(Icons.edit_outlined, size: 20),
          label: const Text('Ubah data acara'),
        ),
      ],
    );
  }

  Widget _barisRingkasan(RingkasanKategori r) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                r.kategori.nama,
                style: const TextStyle(fontSize: AppTheme.isi, color: AppTheme.teks),
              ),
              if (r.peringatan)
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Text(
                    'Melebihi alokasi',
                    style: TextStyle(
                      fontSize: AppTheme.label,
                      color: AppTheme.bahaya,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          formatRupiah(r.sisa),
          style: AppTheme.uang(
            warna: r.sisa < 0 ? AppTheme.bahaya : AppTheme.teks,
            tebal: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
