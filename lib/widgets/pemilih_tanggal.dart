import 'package:flutter/material.dart';

import '../logic/anggaran_rumus.dart';
import '../theme/app_theme.dart';

/// Dialog pemilih tanggal berbahasa Indonesia.
///
/// Ditulis sendiri supaya nama bulan tidak mengikuti bahasa HP dan tidak perlu
/// memuat data bahasa tambahan saat aplikasi dibuka.
Future<DateTime?> pilihTanggal(
  BuildContext context, {
  DateTime? awal,
}) {
  final DateTime dasar = awal ?? DateTime.now();
  return showDialog<DateTime>(
    context: context,
    builder: (BuildContext context) {
      return _DialogTanggal(awal: dasar);
    },
  );
}

class _DialogTanggal extends StatefulWidget {
  const _DialogTanggal({required this.awal});

  final DateTime awal;

  @override
  State<_DialogTanggal> createState() => _DialogTanggalState();
}

class _DialogTanggalState extends State<_DialogTanggal> {
  late int _hari;
  late int _bulan;
  late int _tahun;
  late final List<int> _daftarTahun;

  @override
  void initState() {
    super.initState();
    _hari = widget.awal.day;
    _bulan = widget.awal.month;
    _tahun = widget.awal.year;
    final int tahunIni = DateTime.now().year;
    final int mulai = widget.awal.year < tahunIni - 1
        ? widget.awal.year
        : tahunIni - 1;
    _daftarTahun = List<int>.generate(13, (int i) => mulai + i);
    if (!_daftarTahun.contains(_tahun)) {
      _daftarTahun.add(_tahun);
      _daftarTahun.sort();
    }
  }

  int get _hariMaksimal {
    return DateTime(_tahun, _bulan + 1, 0).day;
  }

  void _jepitHari() {
    final int maksimal = _hariMaksimal;
    if (_hari > maksimal) {
      _hari = maksimal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int maksimal = _hariMaksimal;
    return AlertDialog(
      backgroundColor: AppTheme.kartu,
      title: const Text('Pilih tanggal'),
      content: Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<int>(
              // Kunci ikut berubah saat jumlah hari berubah, supaya nilai
              // FormField ikut terbarui setelah hari dijepit.
              key: ValueKey<String>('hari-$_tahun-$_bulan-$maksimal'),
              initialValue: _hari,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Hari'),
              items: List<DropdownMenuItem<int>>.generate(
                maksimal,
                (int i) => DropdownMenuItem<int>(
                  value: i + 1,
                  child: Text('${i + 1}'),
                ),
              ),
              onChanged: (int? nilai) {
                if (nilai == null) {
                  return;
                }
                setState(() {
                  _hari = nilai;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: DropdownButtonFormField<int>(
              initialValue: _bulan,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Bulan'),
              items: List<DropdownMenuItem<int>>.generate(
                12,
                (int i) => DropdownMenuItem<int>(
                  value: i + 1,
                  child: Text(namaBulan[i], overflow: TextOverflow.ellipsis),
                ),
              ),
              onChanged: (int? nilai) {
                if (nilai == null) {
                  return;
                }
                setState(() {
                  _bulan = nilai;
                  _jepitHari();
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: DropdownButtonFormField<int>(
              initialValue: _tahun,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Tahun'),
              items: _daftarTahun
                  .map(
                    (int tahun) => DropdownMenuItem<int>(
                      value: tahun,
                      child: Text('$tahun'),
                    ),
                  )
                  .toList(),
              onChanged: (int? nilai) {
                if (nilai == null) {
                  return;
                }
                setState(() {
                  _tahun = nilai;
                  _jepitHari();
                });
              },
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(DateTime(_tahun, _bulan, _hari));
          },
          child: const Text('Pilih'),
        ),
      ],
    );
  }
}
