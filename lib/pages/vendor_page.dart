import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../logic/anggaran_rumus.dart';
import '../models/acara.dart';
import '../models/kategori.dart';
import '../models/vendor.dart';
import '../theme/app_theme.dart';
import '../widgets/komponen.dart';
import 'form_vendor_page.dart';

/// Tab Vendor: daftar vendor beserta DP dan pelunasan.
class VendorPage extends StatefulWidget {
  const VendorPage({super.key});

  @override
  State<VendorPage> createState() => _VendorPageState();
}

class _VendorPageState extends State<VendorPage> {
  List<Vendor> _vendor = <Vendor>[];
  List<Kategori> _kategori = <Kategori>[];
  Acara _acara = const Acara.kosong();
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
      final List<Vendor> vendor = await db.ambilVendor();
      final List<Kategori> kategori = await db.ambilKategori();
      final Acara acara = await db.ambilAcara();
      if (!mounted) {
        return;
      }
      setState(() {
        _vendor = vendor;
        _kategori = kategori;
        _acara = acara;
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

  /// Urut menurut urutan kategori lalu nama vendor.
  List<Vendor> get _vendorUrut {
    int urutan(String id) {
      for (final Kategori k in _kategori) {
        if (k.id == id) {
          return k.urutan;
        }
      }
      return 99;
    }

    final List<Vendor> salinan = List<Vendor>.of(_vendor);
    salinan.sort((Vendor a, Vendor b) {
      final int banding = urutan(a.kategoriId).compareTo(urutan(b.kategoriId));
      if (banding != 0) {
        return banding;
      }
      return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
    });
    return salinan;
  }

  String _namaKategori(String id) {
    for (final Kategori k in _kategori) {
      if (k.id == id) {
        return k.nama;
      }
    }
    return id;
  }

  Future<void> _bukaForm({Vendor? vendor}) async {
    final HasilFormVendor? hasil = await Navigator.of(context)
        .push<HasilFormVendor>(
          MaterialPageRoute<HasilFormVendor>(
            builder: (BuildContext c) => FormVendorPage(vendor: vendor),
          ),
        );
    if (!mounted) {
      return;
    }
    await _muat();
    if (!mounted) {
      return;
    }
    switch (hasil) {
      case HasilFormVendor.disimpan:
        pesanSingkat(context, 'Vendor disimpan.');
      case HasilFormVendor.dihapus:
        pesanSingkat(context, 'Vendor dihapus.');
      case null:
        break;
    }
  }

  Future<void> _hapus(Vendor vendor) async {
    final bool? yakin = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.kartu,
          title: const Text('Hapus vendor?'),
          content: Text('Vendor ${vendor.nama} akan dihapus dari daftar.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppTheme.bahaya),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (yakin != true || !mounted) {
      return;
    }
    await AppDatabase.instance.hapusVendor(vendor.id!);
    if (!mounted) {
      return;
    }
    await _muat();
    if (!mounted) {
      return;
    }
    pesanSingkat(context, 'Vendor dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.latar,
      appBar: AppBar(title: const Text('Vendor')),
      body: _isi(),
      floatingActionButton: _memuat || _gagal
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                _bukaForm();
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah vendor'),
            ),
    );
  }

  Widget _isi() {
    if (_memuat) {
      return const TampilanMemuat();
    }
    if (_gagal) {
      return TampilanGagal(ulangi: _muat);
    }
    if (_vendor.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 88),
        children: const <Widget>[
          TampilanKosong(
            ikon: Icons.storefront_outlined,
            judul: 'Belum ada vendor',
            keterangan: 'Tambahkan vendor untuk mencatat biaya, DP, dan pelunasan.',
          ),
        ],
      );
    }
    final List<Vendor> daftar = _vendorUrut;
    final DateTime? batas = _acara.tanggalPelunasan;
    final DateTime hariIni = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: <Widget>[
        for (final Vendor v in daftar)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _kartuVendor(v, batas, hariIni),
          ),
      ],
    );
  }

  Widget _kartuVendor(Vendor v, DateTime? batas, DateTime hariIni) {
    final bool terlambat = terlambatPelunasan(
      tanggalBatas: batas,
      lunas: v.pelunasanLunas,
      hariIni: hariIni,
    );
    return KartuBagian(
      garisBahaya: terlambat,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    _bukaForm(vendor: v);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          v.nama,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _namaKategori(v.kategoriId),
                          style: const TextStyle(
                            fontSize: AppTheme.label,
                            color: AppTheme.teksSekunder,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus vendor',
                onPressed: () {
                  _hapus(v);
                },
                icon: const Icon(Icons.delete_outline, color: AppTheme.bahaya),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              children: <Widget>[
                BarisNilai(
                  label: 'Biaya',
                  nilai: formatRupiah(v.biaya),
                  tebal: true,
                ),
                if (v.katering)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Mengikuti jumlah tamu dan harga per porsi',
                        style: TextStyle(
                          fontSize: AppTheme.label,
                          color: AppTheme.teksSekunder,
                        ),
                      ),
                    ),
                  ),
                BarisNilai(
                  label: 'DP',
                  nilai: formatRupiah(v.dp),
                  tambahan: ChipStatus(
                    label: v.dpLunas ? 'Sudah dibayar' : 'Belum dibayar',
                    lunas: v.dpLunas,
                  ),
                ),
                BarisNilai(
                  label: 'Pelunasan',
                  nilai: formatRupiah(v.pelunasan),
                  tambahan: ChipStatus(
                    label: v.pelunasanLunas ? 'Sudah dibayar' : 'Belum dibayar',
                    lunas: v.pelunasanLunas,
                  ),
                ),
                BarisNilai(
                  label: 'Batas pelunasan',
                  nilai: batas == null
                      ? 'Tanggal acara belum diisi'
                      : formatTanggal(batas),
                  warna: batas == null ? AppTheme.teksSekunder : AppTheme.teks,
                ),
                if (terlambat) ...<Widget>[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  Semantics(
                    liveRegion: true,
                    child: KalimatPeringatan(
                      'Pelunasan terlambat. Batas ${formatTanggal(batas)} '
                      'sudah lewat.',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
