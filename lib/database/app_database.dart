import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../logic/anggaran_rumus.dart';
import '../models/acara.dart';
import '../models/kategori.dart';
import '../models/tamu.dart';
import '../models/vendor.dart';

/// Dinaikkan setiap kali data berubah, supaya tab lain memuat ulang.
final ValueNotifier<int> versiData = ValueNotifier<int>(0);

/// Membuka dan mengubah basis data sqflite aplikasi.
class AppDatabase {
  AppDatabase({DatabaseFactory? factory, String? namaBerkas})
    : _factory = factory ?? databaseFactory,
      _namaBerkas = namaBerkas ?? 'anggaran_pernikahan.db';

  /// Dipakai aplikasi di HP. Uji widget menggantinya dengan basis data
  /// dalam memori.
  static AppDatabase instance = AppDatabase();

  final DatabaseFactory _factory;
  final String _namaBerkas;
  Database? _db;

  Future<Database> get database async {
    final Database? ada = _db;
    if (ada != null) {
      return ada;
    }
    final Database baru = await _buka();
    _db = baru;
    return baru;
  }

  Future<Database> _buka() async {    final String lokasi;
    if (_namaBerkas == inMemoryDatabasePath) {
      lokasi = _namaBerkas;
    } else {
      lokasi = p.join(await _factory.getDatabasesPath(), _namaBerkas);
    }
    return _factory.openDatabase(
      lokasi,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database db, int version) async {
          await _buatTabel(db);
          await _isiAwal(db);
        },
      ),
    );
  }

  Future<void> _buatTabel(Database db) async {
    await db.execute('''
      CREATE TABLE acara (
        id INTEGER PRIMARY KEY,
        total_anggaran INTEGER NOT NULL DEFAULT 0,
        tanggal_acara TEXT,
        jumlah_tamu INTEGER NOT NULL DEFAULT 0,
        harga_per_porsi INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE kategori (
        id TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        persen INTEGER NOT NULL,
        urutan INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE vendor (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori_id TEXT NOT NULL REFERENCES kategori(id) ON DELETE RESTRICT,
        biaya INTEGER NOT NULL,
        dp INTEGER NOT NULL DEFAULT 0,
        dp_lunas INTEGER NOT NULL DEFAULT 0,
        pelunasan_lunas INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE tamu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('menunggu', 'hadir', 'tidak_hadir'))
      )
    ''');
  }

  Future<void> _isiAwal(Database db) async {
    await db.insert('acara', const Acara.kosong().toMap());
    for (var i = 0; i < kategoriRumus.length; i++) {
      final KategoriRumus rumus = kategoriRumus[i];
      await db.insert('kategori', <String, Object?>{
        'id': rumus.id,
        'nama': rumus.nama,
        'persen': rumus.persen,
        'urutan': i,
      });
    }
  }

  void _berubah() {
    versiData.value++;
  }

  /// Menutup basis data. Dipakai uji supaya tiap uji mulai dari data kosong.
  Future<void> tutup() async {
    final Database? ada = _db;
    _db = null;
    if (ada != null) {
      await ada.close();
    }
  }

  Future<Acara> ambilAcara() async {
    final Database db = await database;
    final List<Map<String, Object?>> baris = await db.query(
      'acara',
      where: 'id = ?',
      whereArgs: <Object?>[Acara.idBaris],
      limit: 1,
    );
    if (baris.isEmpty) {
      return const Acara.kosong();
    }
    return Acara.fromMap(baris.first);
  }

  Future<void> simpanAcara(Acara acara) async {
    final Database db = await database;
    final int biaya = acara.biayaKatering;
    // Satu transaksi: pemeriksaan DP, penulisan acara, dan pembaruan biaya
    // vendor katering. Bila salah satu gagal, acara juga tidak tersimpan.
    await db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> katering = await txn.query(
        'vendor',
        columns: <String>['id', 'dp'],
        where: 'kategori_id = ?',
        whereArgs: <Object?>[kategoriKateringId],
      );
      for (final Map<String, Object?> baris in katering) {
        final int dpLama = (baris['dp'] as int?) ?? 0;
        if (dpLama > biaya) {
          throw StateError(
            'DP vendor katering lebih besar dari biaya katering yang baru. '
            'Sesuaikan DP vendor katering dulu.',
          );
        }
      }
      await txn.insert(
        'acara',
        acara.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _selaraskanBiayaKatering(txn, katering, biaya);
    });
    _berubah();
  }

  /// Vendor katering mengikuti rumus, jadi biayanya ikut diperbarui.
  /// DP tidak diturunkan di sini. Penyimpanan sudah ditolak bila DP melebihi biaya baru.
  Future<void> _selaraskanBiayaKatering(
    DatabaseExecutor db,
    List<Map<String, Object?>> katering,
    int biaya,
  ) async {
    for (final Map<String, Object?> baris in katering) {
      await db.update(
        'vendor',
        <String, Object?>{'biaya': biaya},
        where: 'id = ?',
        whereArgs: <Object?>[baris['id']],
      );
    }
  }

  Future<List<Kategori>> ambilKategori() async {
    final Database db = await database;
    final List<Map<String, Object?>> baris = await db.query(
      'kategori',
      orderBy: 'urutan ASC',
    );
    return baris.map(Kategori.fromMap).toList();
  }

  Future<List<Vendor>> ambilVendor() async {
    final Database db = await database;
    final List<Map<String, Object?>> baris = await db.query(
      'vendor',
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    final List<Vendor> daftar = baris.map(Vendor.fromMap).toList();
    // Biaya katering selalu dari rumus acara, supaya kartu Vendor dan tab
    // Anggaran sama meski baris lama tertinggal. DP tidak diubah.
    final Acara acara = await ambilAcara();
    return daftar
        .map(
          (Vendor v) => v.kategoriId == kategoriKateringId
              ? v.copyWith(biaya: acara.biayaKatering)
              : v,
        )
        .toList();
  }

  /// Menyimpan vendor baru atau perubahan vendor lama.
  ///
  /// Vendor katering hanya boleh satu, dan biayanya selalu dari rumus.
  Future<int> simpanVendor(Vendor vendor) async {
    final Database db = await database;
    final Acara acara = await ambilAcara();
    final int biaya = vendor.kategoriId == kategoriKateringId
        ? acara.biayaKatering
        : vendor.biaya;
    if (biaya < 0) {
      throw ArgumentError('Biaya tidak boleh negatif.');
    }
    if (vendor.dp < 0) {
      throw ArgumentError('DP tidak boleh kurang dari Rp0.');
    }
    if (vendor.dp > biaya) {
      throw ArgumentError('DP tidak boleh lebih dari biaya.');
    }
    if (vendor.kategoriId == kategoriKateringId) {
      final List<Map<String, Object?>> katering = await db.query(
        'vendor',
        columns: <String>['id'],
        where: 'kategori_id = ?',
        whereArgs: <Object?>[kategoriKateringId],
      );
      final bool sudahAda = katering.any(
        (Map<String, Object?> baris) => baris['id'] != vendor.id,
      );
      if (sudahAda) {
        throw ArgumentError('Vendor katering hanya boleh satu.');
      }
    }
    final Vendor tersimpan = vendor.copyWith(biaya: biaya);
    final int id;
    if (tersimpan.id == null) {
      id = await db.insert('vendor', tersimpan.toMap());
    } else {
      await db.update(
        'vendor',
        tersimpan.toMap(),
        where: 'id = ?',
        whereArgs: <Object?>[tersimpan.id],
      );
      id = tersimpan.id!;
    }
    _berubah();
    return id;
  }

  Future<void> hapusVendor(int id) async {
    final Database db = await database;
    await db.delete('vendor', where: 'id = ?', whereArgs: <Object?>[id]);
    _berubah();
  }

  Future<List<Tamu>> ambilTamu() async {
    final Database db = await database;
    final List<Map<String, Object?>> baris = await db.query(
      'tamu',
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return baris.map(Tamu.fromMap).toList();
  }

  Future<int> simpanTamu(Tamu tamu) async {
    final Database db = await database;
    final int id;
    if (tamu.id == null) {
      id = await db.insert('tamu', tamu.toMap());
    } else {
      await db.update(
        'tamu',
        tamu.toMap(),
        where: 'id = ?',
        whereArgs: <Object?>[tamu.id],
      );
      id = tamu.id!;
    }
    _berubah();
    return id;
  }

  Future<void> hapusTamu(int id) async {
    final Database db = await database;
    await db.delete('tamu', where: 'id = ?', whereArgs: <Object?>[id]);
    _berubah();
  }
}
