import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../models/tamu.dart';
import '../theme/app_theme.dart';
import '../widgets/komponen.dart';

/// Tab Tamu: daftar tamu dan status konfirmasi kehadiran.
class TamuPage extends StatefulWidget {
  const TamuPage({super.key});

  @override
  State<TamuPage> createState() => _TamuPageState();
}

class _TamuPageState extends State<TamuPage> {
  List<Tamu> _tamu = <Tamu>[];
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
      final List<Tamu> tamu = await AppDatabase.instance.ambilTamu();
      if (!mounted) {
        return;
      }
      setState(() {
        _tamu = tamu;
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

  int _jumlah(StatusTamu status) {
    return _tamu.where((Tamu t) => t.status == status).length;
  }

  Future<void> _bukaLembar({Tamu? tamu}) async {
    final _HasilTamu? hasil = await showModalBottomSheet<_HasilTamu>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.kartu,
      builder: (BuildContext context) => _LembarTamu(tamu: tamu),
    );
    if (hasil == null || !mounted) {
      return;
    }
    if (hasil.hapus && tamu?.id != null) {
      await AppDatabase.instance.hapusTamu(tamu!.id!);
      if (!mounted) {
        return;
      }
      await _muat();
      if (!mounted) {
        return;
      }
      pesanSingkat(context, 'Tamu dihapus.');
      return;
    }
    final Tamu? disimpan = hasil.tamu;
    if (disimpan == null) {
      return;
    }
    await AppDatabase.instance.simpanTamu(disimpan);
    if (!mounted) {
      return;
    }
    await _muat();
    if (!mounted) {
      return;
    }
    pesanSingkat(context, 'Tamu disimpan.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.latar,
      appBar: AppBar(title: const Text('Tamu')),
      body: _isi(),
      floatingActionButton: _memuat || _gagal
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                _bukaLembar();
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Tambah tamu'),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: <Widget>[
        const KartuInfo(
          'Jumlah tamu untuk katering diubah di Data acara. Daftar ini tidak '
          'mengubah jumlah porsi.',
        ),
        const SizedBox(height: 12),
        _ringkasanStatus(),
        const SizedBox(height: 12),
        if (_tamu.isEmpty)
          const KartuBagian(
            padding: EdgeInsets.all(20),
            child: TampilanKosong(
              ikon: Icons.groups_outlined,
              judul: 'Belum ada tamu',
              keterangan:
                  'Tambahkan nama tamu untuk mencatat konfirmasi hadir.',
            ),
          )
        else
          _daftarTamu(),
      ],
    );
  }

  Widget _ringkasanStatus() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < StatusTamu.values.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _kotakStatus(StatusTamu.values[i])),
          ],
        ],
      ),
    );
  }

  Widget _kotakStatus(StatusTamu status) {
    return KartuBagian(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${_jumlah(status)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: warnaStatusTamu(status.nilai),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            status.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppTheme.label,
              color: AppTheme.teksSekunder,
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftarTamu() {
    return KartuBagian(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < _tamu.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: () {
                _bukaLembar(tamu: _tamu[i]);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _tamu[i].nama,
                        style: const TextStyle(
                          fontSize: AppTheme.isi,
                          color: AppTheme.teks,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          ikonStatusTamu(_tamu[i].status.nilai),
                          size: 16,
                          color: warnaStatusTamu(_tamu[i].status.nilai),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _tamu[i].status.label,
                          style: TextStyle(
                            fontSize: AppTheme.label,
                            fontWeight: FontWeight.w500,
                            color: warnaStatusTamu(_tamu[i].status.nilai),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Hasil lembar tamu: data yang disimpan atau permintaan hapus.
class _HasilTamu {
  const _HasilTamu.simpan(this.tamu) : hapus = false;

  const _HasilTamu.hapus() : tamu = null, hapus = true;

  final Tamu? tamu;
  final bool hapus;
}

/// Lembar tambah atau ubah tamu.
class _LembarTamu extends StatefulWidget {
  const _LembarTamu({this.tamu});

  final Tamu? tamu;

  @override
  State<_LembarTamu> createState() => _LembarTamuState();
}

class _LembarTamuState extends State<_LembarTamu> {
  late final TextEditingController _nama;
  late StatusTamu _status;
  bool _sudahDisentuh = false;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.tamu?.nama ?? '');
    _status = widget.tamu?.status ?? StatusTamu.menunggu;
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  String? get _pesanNama {
    if (_nama.text.trim().isEmpty) {
      return 'Nama tamu wajib diisi.';
    }
    return null;
  }

  Future<void> _hapus() async {
    final Tamu? tamu = widget.tamu;
    if (tamu == null) {
      return;
    }
    final bool? yakin = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.kartu,
          title: const Text('Hapus tamu?'),
          content: Text('${tamu.nama} akan dihapus dari daftar.'),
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
    Navigator.of(context).pop(const _HasilTamu.hapus());
  }

  void _simpan() {
    setState(() {
      _sudahDisentuh = true;
    });
    if (_pesanNama != null) {
      return;
    }
    Navigator.of(context).pop(
      _HasilTamu.simpan(
        Tamu(
          id: widget.tamu?.id,
          nama: _nama.text.trim(),
          status: _status,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            widget.tamu == null ? 'Tambah tamu' : 'Ubah tamu',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nama,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nama tamu',
              hintText: 'Contoh: Wayan',
              errorText: _sudahDisentuh ? _pesanNama : null,
            ),
            onChanged: (String _) {
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Status',
            style: TextStyle(fontSize: AppTheme.label, color: AppTheme.teksSekunder),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<StatusTamu>(
              segments: StatusTamu.values
                  .map(
                    (StatusTamu s) => ButtonSegment<StatusTamu>(
                      value: s,
                      label: Text(s.label),
                    ),
                  )
                  .toList(),
              selected: <StatusTamu>{_status},
              showSelectedIcon: false,
              onSelectionChanged: (Set<StatusTamu> nilai) {
                setState(() {
                  _status = nilai.first;
                });
              },
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _simpan, child: const Text('Simpan')),
          if (widget.tamu != null) ...<Widget>[
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: AppTheme.bahaya),
                onPressed: _hapus,
                child: const Text('Hapus tamu'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
