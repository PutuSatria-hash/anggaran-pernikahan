import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../logic/anggaran_rumus.dart';
import '../models/acara.dart';
import '../models/kategori.dart';
import '../models/vendor.dart';
import '../theme/app_theme.dart';
import '../widgets/komponen.dart';

/// Hasil layar Form vendor, supaya daftar tahu pesan mana yang ditampilkan.
enum HasilFormVendor {
  /// Vendor baru atau perubahan tersimpan.
  disimpan,

  /// Vendor dihapus dari form ubah.
  dihapus,
}

/// Form tambah dan ubah vendor, dibuka dari daftar vendor.
class FormVendorPage extends StatefulWidget {
  const FormVendorPage({super.key, this.vendor});

  final Vendor? vendor;

  @override
  State<FormVendorPage> createState() => _FormVendorPageState();
}

class _FormVendorPageState extends State<FormVendorPage> {
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _biaya = TextEditingController();
  final TextEditingController _dp = TextEditingController();

  List<Kategori> _kategori = <Kategori>[];
  Acara _acara = const Acara.kosong();
  String? _kategoriId;
  bool _dpLunas = false;
  bool _pelunasanLunas = false;
  bool _memuat = true;
  bool _gagal = false;
  bool _menyimpan = false;
  bool _sudahDisentuh = false;
  bool _adaKateringLain = false;

  @override
  void initState() {
    super.initState();
    final Vendor? v = widget.vendor;
    if (v != null) {
      _nama.text = v.nama;
      _biaya.text = '${v.biaya}';
      _dp.text = v.dp == 0 ? '' : '${v.dp}';
      _kategoriId = v.kategoriId;
      _dpLunas = v.dpLunas;
      _pelunasanLunas = v.pelunasanLunas;
    }
    _muat();
  }

  @override
  void dispose() {
    _nama.dispose();
    _biaya.dispose();
    _dp.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final AppDatabase db = AppDatabase.instance;
      final List<Kategori> kategori = await db.ambilKategori();
      final Acara acara = await db.ambilAcara();
      final List<Vendor> semua = await db.ambilVendor();
      if (!mounted) {
        return;
      }
      setState(() {
        _kategori = kategori;
        _acara = acara;
        _adaKateringLain = semua.any(
          (Vendor v) =>
              v.kategoriId == kategoriKateringId && v.id != widget.vendor?.id,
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

  bool get _katering => _kategoriId == kategoriKateringId;

  /// Katering kedua ditolak: tombol Simpan nonaktif.
  bool get _kateringBentrok => _katering && _adaKateringLain;

  int get _biayaAngka {
    if (_katering) {
      return _acara.biayaKatering;
    }
    return bacaAngka(_biaya.text) ?? 0;
  }

  int get _dpAngka => bacaAngka(_dp.text) ?? 0;

  String? get _pesanNama {
    if (_nama.text.trim().isEmpty) {
      return 'Nama vendor wajib diisi.';
    }
    return null;
  }

  String? get _pesanKategori {
    if (_kategoriId == null) {
      return 'Pilih kategori.';
    }
    return null;
  }

  String? get _pesanBiaya {
    if (_katering) {
      return null;
    }
    if (_biaya.text.trim().isEmpty) {
      return 'Biaya tidak boleh negatif dan harus angka bulat.';
    }
    if (bacaAngka(_biaya.text) == null) {
      return 'Biaya tidak boleh negatif dan harus angka bulat.';
    }
    return null;
  }

  String? get _pesanDp {
    final String teks = _dp.text.trim();
    if (teks.isEmpty) {
      return null;
    }
    if (isianBertandaMinus(teks)) {
      return 'DP tidak boleh kurang dari Rp0.';
    }
    final int? dp = bacaAngka(teks);
    if (dp == null) {
      return 'Isi dengan angka bulat, tidak boleh negatif.';
    }
    if (dp > _biayaAngka) {
      return 'DP tidak boleh lebih dari biaya.';
    }
    return null;
  }

  bool get _bolehSimpan {
    return _pesanNama == null &&
        _pesanKategori == null &&
        _pesanBiaya == null &&
        _pesanDp == null &&
        !_kateringBentrok &&
        !_menyimpan;
  }

  void _gantiKategori(String? id) {
    setState(() {
      _kategoriId = id;
      _sudahDisentuh = true;
      if (_katering) {
        _biaya.text = '${_acara.biayaKatering}';
        // DP tidak dijepit. Bila DP lebih besar, Simpan nonaktif dan pesan
        // DP tidak boleh lebih dari biaya muncul.
      }
    });
  }

  Future<void> _hapus() async {
    final Vendor? v = widget.vendor;
    if (v?.id == null || _menyimpan) {
      return;
    }
    final bool? yakin = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.kartu,
          title: const Text('Hapus vendor?'),
          content: Text('Vendor ${v!.nama} akan dihapus dari daftar.'),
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
    await AppDatabase.instance.hapusVendor(v!.id!);
    if (!mounted) {
      return;
    }
    // Hasil hapus berbeda dari hasil simpan, supaya pesan di daftar tepat.
    Navigator.of(context).pop(HasilFormVendor.dihapus);
  }

  Future<void> _simpan() async {
    if (!_bolehSimpan) {
      return;
    }
    setState(() {
      _menyimpan = true;
    });
    final Vendor vendor = Vendor(
      id: widget.vendor?.id,
      nama: _nama.text.trim(),
      kategoriId: _kategoriId!,
      biaya: _biayaAngka,
      dp: _dpAngka,
      dpLunas: _dpLunas,
      pelunasanLunas: _pelunasanLunas,
    );
    try {
      await AppDatabase.instance.simpanVendor(vendor);
      // Status dipulihkan lebih dulu, lalu pop hanya bila form masih rute
      // paling atas.
      if (!mounted) {
        return;
      }
      setState(() {
        _menyimpan = false;
      });
      if (!_ruteAktif) {
        return;
      }
      Navigator.of(context).pop(HasilFormVendor.disimpan);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _menyimpan = false;
      });
      if (!_ruteAktif) {
        return;
      }
      pesanSingkat(context, 'Gagal menyimpan. Coba lagi.');
    }
  }

  /// True bila layar ini masih rute paling atas.
  bool get _ruteAktif => ModalRoute.of(context)?.isCurrent ?? false;

  @override
  Widget build(BuildContext context) {
    return PopScope<HasilFormVendor>(
      // Selama menyimpan, kembali tidak melakukan apa-apa.
      canPop: !_menyimpan,
      onPopInvokedWithResult: (bool didPop, HasilFormVendor? hasil) {
        // Keluar tanpa menyimpan tidak perlu hasil.
      },
      child: Scaffold(
        backgroundColor: AppTheme.latar,
        appBar: AppBar(
          title: Text(widget.vendor == null ? 'Tambah vendor' : 'Ubah vendor'),
          automaticallyImplyLeading: !_menyimpan,
          actions: <Widget>[
            if (widget.vendor != null)
              IconButton(
                tooltip: 'Hapus vendor',
                onPressed: _menyimpan ? null : _hapus,
                icon: const Icon(Icons.delete_outline, color: AppTheme.bahaya),
              ),
          ],
        ),
        body: _isi(),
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
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: <Widget>[
              _kartuIsian(),
              const SizedBox(height: 12),
              _kartuPelunasan(),
            ],
          ),
        ),
        Container(
          color: AppTheme.latar,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _bolehSimpan ? _simpan : null,
            child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
          ),
        ),
      ],
    );
  }

  Widget _kartuIsian() {
    final bool tampilPesan = _sudahDisentuh;
    return KartuBagian(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nama vendor',
              hintText: 'Contoh: Sari Rasa',
              errorText: tampilPesan ? _pesanNama : null,
            ),
            onChanged: (String _) {
              setState(() {
                _sudahDisentuh = true;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _kategoriId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Kategori',
              hintText: 'Pilih kategori.',
              errorText: tampilPesan ? _pesanKategori : null,
            ),
            items: _kategori
                .map(
                  (Kategori k) => DropdownMenuItem<String>(
                    value: k.id,
                    child: Text(k.nama),
                  ),
                )
                .toList(),
            onChanged: _menyimpan ? null : _gantiKategori,
          ),
          if (_kateringBentrok)
            const KalimatPeringatan(
              'Vendor katering sudah ada. Ubah vendor katering yang sudah ada.',
              liveRegion: true,
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _biaya,
            readOnly: _katering,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Biaya',
              prefixText: 'Rp ',
              suffixIcon: _katering
                  ? const Icon(Icons.lock_outline, size: 20)
                  : null,
              hintText: 'Contoh: 12000000',
              errorText: tampilPesan && !_katering ? _pesanBiaya : null,
            ),
            onChanged: (String _) {
              setState(() {
                _sudahDisentuh = true;
              });
            },
          ),
          if (_katering)
            const KalimatInfo(
              'Biaya katering mengikuti jumlah tamu dan harga per porsi di '
              'Data acara.',
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _dp,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'DP',
              prefixText: 'Rp ',
              hintText: '0',
              errorText: tampilPesan ? _pesanDp : null,
            ),
            onChanged: (String _) {
              setState(() {
                _sudahDisentuh = true;
              });
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Status DP',
            style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const <ButtonSegment<bool>>[
              ButtonSegment<bool>(value: false, label: Text('Belum dibayar')),
              ButtonSegment<bool>(value: true, label: Text('Sudah dibayar')),
            ],
            selected: <bool>{_dpLunas},
            showSelectedIcon: false,
            onSelectionChanged: (Set<bool> nilai) {
              setState(() {
                _dpLunas = nilai.first;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _kartuPelunasan() {
    final int pelunasan = hitungPelunasan(_biayaAngka, _dpAngka);
    final DateTime? batas = _acara.tanggalPelunasan;
    final bool terlambat = terlambatPelunasan(
      tanggalBatas: batas,
      lunas: _pelunasanLunas,
      hariIni: DateTime.now(),
    );
    return KartuBagian(
      garisBahaya: terlambat,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BarisNilai(
            label: 'Nominal pelunasan',
            nilai: formatRupiah(pelunasan < 0 ? 0 : pelunasan),
            tebal: true,
          ),
          const Text(
            'Dihitung otomatis dari biaya dikurangi DP.',
            style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
          ),
          const SizedBox(height: 16),
          const Text(
            'Status pelunasan',
            style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const <ButtonSegment<bool>>[
              ButtonSegment<bool>(value: false, label: Text('Belum dibayar')),
              ButtonSegment<bool>(value: true, label: Text('Sudah dibayar')),
            ],
            selected: <bool>{_pelunasanLunas},
            showSelectedIcon: false,
            onSelectionChanged: (Set<bool> nilai) {
              setState(() {
                _pelunasanLunas = nilai.first;
              });
            },
          ),
          const SizedBox(height: 12),
          BarisNilai(
            label: 'Tanggal paling lambat pelunasan',
            nilai: batas == null
                ? 'Tanggal acara belum diisi.'
                : formatTanggal(batas),
            warna: batas == null ? AppTheme.teksSekunder : AppTheme.teks,
          ),
          if (terlambat)
            Semantics(
              liveRegion: true,
              child: KalimatPeringatan(
                'Pelunasan terlambat. Batas ${formatTanggal(batas)} sudah lewat.',
              ),
            ),
        ],
      ),
    );
  }
}
