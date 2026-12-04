import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../logic/anggaran_rumus.dart';
import '../models/acara.dart';
import '../models/kategori.dart';
import '../models/ringkasan.dart';
import '../models/vendor.dart';
import '../theme/app_theme.dart';
import '../widgets/komponen.dart';

/// Tab Anggaran: enam kartu kategori. Tanpa tombol ke Data acara.
class AnggaranPage extends StatefulWidget {
  const AnggaranPage({super.key});

  @override
  State<AnggaranPage> createState() => _AnggaranPageState();
}

class _AnggaranPageState extends State<AnggaranPage> {
  Acara _acara = const Acara.kosong();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.latar,
      appBar: AppBar(title: const Text('Anggaran')),
      body: _isi(),
    );
  }

  Widget _isi() {
    if (_memuat) {
      return const TampilanMemuat();
    }
    final RingkasanAnggaran? ringkasan = _ringkasan;
    if (_gagal || ringkasan == null) {
      return TampilanGagal(ulangi: _muat);
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: <Widget>[
          if (_acara.totalAnggaran == 0) ...<Widget>[
            const KartuInfo(
              'Total anggaran belum diisi. Buka Beranda, lalu ketuk Ubah data '
              'acara.',
            ),
            const SizedBox(height: 12),
          ],
          for (final RingkasanKategori r in ringkasan.kategori)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _kartuKategori(r, ringkasan),
            ),
        ],
      ),
    );
  }

  Widget _kartuKategori(RingkasanKategori r, RingkasanAnggaran ringkasan) {
    return KartuBagian(
      garisBahaya: r.peringatan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  r.kategori.nama,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ChipPersen('${r.kategori.persen}%'),
            ],
          ),
          const SizedBox(height: 10),
          BarisNilai(
            label: 'Alokasi',
            nilai: formatRupiah(r.alokasi),
          ),
          BarisNilai(
            label: 'Terpakai',
            nilai: formatRupiah(r.biaya),
          ),
          BarisNilai(
            label: 'Sisa',
            nilai: formatRupiah(r.sisa),
            warna: r.sisa < 0 ? AppTheme.bahaya : AppTheme.teks,
            tebal: true,
          ),
          if (r.kategori.id == kategoriKateringId) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              '${ringkasan.porsiKatering} porsi × '
              '${formatRupiah(ringkasan.hargaPerPorsi)}',
              style: const TextStyle(
                fontSize: AppTheme.label,
                color: AppTheme.teksSekunder,
              ),
            ),
          ],
          if (r.peringatan) ...<Widget>[
            const SizedBox(height: 12),
            const Divider(height: 1),
            KalimatPeringatan(
              'Terpakai ${formatRupiah(r.biaya)} melebihi alokasi '
              '${formatRupiah(r.alokasi)}.',
            ),
          ],
        ],
      ),
    );
  }
}
