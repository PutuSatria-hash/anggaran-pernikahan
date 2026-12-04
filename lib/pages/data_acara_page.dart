import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../logic/anggaran_rumus.dart';
import '../models/acara.dart';
import '../theme/app_theme.dart';
import '../widgets/komponen.dart';
import '../widgets/pemilih_tanggal.dart';

/// Halaman data acara, hanya dibuka dari Beranda.
class DataAcaraPage extends StatefulWidget {
  const DataAcaraPage({super.key});

  @override
  State<DataAcaraPage> createState() => _DataAcaraPageState();
}

class _DataAcaraPageState extends State<DataAcaraPage> {
  final TextEditingController _total = TextEditingController();
  final TextEditingController _tamu = TextEditingController();
  final TextEditingController _harga = TextEditingController();
  DateTime? _tanggal;
  bool _memuat = true;
  bool _gagal = false;
  bool _menyimpan = false;
  bool _adaPerubahan = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _total.dispose();
    _tamu.dispose();
    _harga.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final Acara acara = await AppDatabase.instance.ambilAcara();
      if (!mounted) {
        return;
      }
      setState(() {
        _total.text = acara.totalAnggaran == 0 ? '' : '${acara.totalAnggaran}';
        _tamu.text = acara.jumlahTamu == 0 ? '' : '${acara.jumlahTamu}';
        _harga.text = acara.hargaPerPorsi == 0 ? '' : '${acara.hargaPerPorsi}';
        _tanggal = acara.tanggalAcara;
        _memuat = false;
        _gagal = false;
        _adaPerubahan = false;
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

  /// Null bila isian bukan angka sah. Kosong dibaca 0.
  int? get _totalAnggaran => bacaAngka(_total.text);
  int? get _jumlahTamu => bacaAngka(_tamu.text);
  int? get _hargaPerPorsi => bacaAngka(_harga.text);

  int get _totalPratinjau => _totalAnggaran ?? 0;
  int get _tamuPratinjau => _jumlahTamu ?? 0;
  int get _hargaPratinjau => _hargaPerPorsi ?? 0;

  String? get _pesanTotal {
    if (_total.text.trim().isEmpty) {
      return null;
    }
    if (_totalAnggaran == null) {
      return 'Isi dengan angka bulat, tidak boleh negatif.';
    }
    return null;
  }

  String? get _pesanTamu {
    if (_tamu.text.trim().isEmpty) {
      return null;
    }
    if (_jumlahTamu == null) {
      return 'Isi dengan angka bulat, tidak boleh negatif.';
    }
    return null;
  }

  String? get _pesanHarga {
    if (_harga.text.trim().isEmpty) {
      return null;
    }
    if (_hargaPerPorsi == null) {
      return 'Isi dengan angka bulat, tidak boleh negatif.';
    }
    return null;
  }

  bool get _isianSah =>
      _totalAnggaran != null && _jumlahTamu != null && _hargaPerPorsi != null;

  void _tandai() {
    if (_adaPerubahan) {
      setState(() {});
      return;
    }
    setState(() {
      _adaPerubahan = true;
    });
  }

  Future<void> _pilihTanggal() async {
    if (_menyimpan) {
      return;
    }
    final DateTime? hasil = await pilihTanggal(context, awal: _tanggal);
    if (hasil == null || !mounted) {
      return;
    }
    setState(() {
      _tanggal = hasil;
      _adaPerubahan = true;
    });
  }

  /// Dialog saat keluar dengan perubahan belum disimpan.
  ///
  /// Selama menyimpan, keluar tidak melakukan apa-apa.
  Future<bool> _bolehKeluar() async {
    if (_menyimpan) {
      return false;
    }
    if (!_adaPerubahan) {
      return true;
    }
    final bool? buang = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.kartu,
          title: const Text('Buang perubahan?'),
          content: const Text('Isian yang belum disimpan akan hilang.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Lanjut mengisi'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppTheme.bahaya),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Buang'),
            ),
          ],
        );
      },
    );
    return buang ?? false;
  }

  Future<void> _simpan() async {
    if (!_isianSah) {
      return;
    }
    setState(() {
      _menyimpan = true;
    });
    final Acara acara = Acara(
      totalAnggaran: _totalAnggaran!,
      tanggalAcara: _tanggal,
      jumlahTamu: _jumlahTamu!,
      hargaPerPorsi: _hargaPerPorsi!,
    );
    try {
      await AppDatabase.instance.simpanAcara(acara);
      // Status dipulihkan lebih dulu, juga bila rute sedang tertutup dialog.
      // Tanpa ini form bisa tertahan berstatus "Menyimpan...".
      if (!mounted) {
        return;
      }
      setState(() {
        _menyimpan = false;
        _adaPerubahan = false;
      });
      // Pop hanya bila form masih rute paling atas.
      if (!_ruteAktif) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _menyimpan = false;
      });
      if (!_ruteAktif) {
        return;
      }
      final String pesan = e is StateError
          ? e.message
          : 'Gagal menyimpan. Coba lagi.';
      pesanSingkat(context, pesan);
    }
  }

  /// True bila layar ini masih rute paling atas.
  bool get _ruteAktif => ModalRoute.of(context)?.isCurrent ?? false;

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: !_adaPerubahan && !_menyimpan,
      onPopInvokedWithResult: (bool didPop, bool? hasil) async {
        if (didPop) {
          return;
        }
        final bool keluar = await _bolehKeluar();
        if (!keluar || !mounted) {
          return;
        }
        Navigator.of(this.context).pop(false);
      },
      child: Scaffold(
        backgroundColor: AppTheme.latar,
        appBar: AppBar(title: const Text('Data acara')),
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
              const SizedBox(height: 20),
              const JudulBagian('Pratinjau'),
              _kartuKatering(),
              const SizedBox(height: 12),
              _kartuAlokasi(),
              const SizedBox(height: 12),
              _kartuPelunasan(),
            ],
          ),
        ),
        Container(
          color: AppTheme.latar,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _menyimpan ? null : _simpan,
            child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
          ),
        ),
      ],
    );
  }

  Widget _kartuIsian() {
    return KartuBagian(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _total,
            enabled: !_menyimpan,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Total anggaran',
              prefixText: 'Rp ',
              hintText: 'Contoh: 100000000',
              errorText: _pesanTotal,
            ),
            onChanged: (String _) {
              _tandai();
            },
          ),
          const SizedBox(height: 16),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _menyimpan ? null : _pilihTanggal,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Tanggal acara',
                enabled: !_menyimpan,
                suffixIcon: _tanggal == null
                    ? const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: Icon(Icons.calendar_today, size: 20),
                      )
                    : TextButton(
                        onPressed: _menyimpan
                            ? null
                            : () {
                                setState(() {
                                  _tanggal = null;
                                  _adaPerubahan = true;
                                });
                              },
                        child: const Text('Kosongkan'),
                      ),
              ),
              child: Text(
                _tanggal == null ? 'Belum diisi' : formatTanggal(_tanggal),
                style: TextStyle(
                  fontSize: AppTheme.isi,
                  color: _tanggal == null
                      ? AppTheme.teksSekunder
                      : AppTheme.teks,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _tamu,
            enabled: !_menyimpan,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Jumlah tamu rencana',
              suffixText: 'orang',
              hintText: '300',
              errorText: _pesanTamu,
            ),
            onChanged: (String _) {
              _tandai();
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _harga,
            enabled: !_menyimpan,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Harga per porsi',
              prefixText: 'Rp ',
              hintText: '45000',
              errorText: _pesanHarga,
            ),
            onChanged: (String _) {
              _tandai();
            },
          ),
        ],
      ),
    );
  }

  Widget _kartuKatering() {
    return KartuBagian(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BarisNilai(
            label: 'Jumlah porsi',
            nilai: '${hitungPorsiKatering(_tamuPratinjau)} porsi',
            tebal: true,
          ),
          BarisNilai(
            label: 'Biaya katering',
            nilai: formatRupiah(
              hitungBiayaKatering(_tamuPratinjau, _hargaPratinjau),
            ),
            tebal: true,
          ),
          const SizedBox(height: 4),
          const Text(
            'Porsi = jumlah tamu × 1,1, dibulatkan ke atas.',
            style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
          ),
        ],
      ),
    );
  }

  Widget _kartuAlokasi() {
    final Map<String, int> alokasi = hitungAlokasi(_totalPratinjau);
    return KartuBagian(
      child: Column(
        children: <Widget>[
          for (final KategoriRumus k in kategoriRumus)
            BarisNilai(
              label: k.nama,
              nilai: formatRupiah(alokasi[k.id] ?? 0),
            ),
        ],
      ),
    );
  }

  Widget _kartuPelunasan() {
    final DateTime? batas = hitungTanggalPelunasan(_tanggal);
    return KartuBagian(
      child: batas == null
          ? const KalimatInfo(
              'Isi tanggal acara untuk melihat batas pelunasan.',
            )
          : BarisNilai(
              label: 'Batas pelunasan vendor',
              nilai: formatTanggal(batas),
              tebal: true,
            ),
    );
  }
}
