import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/pelanggan_model.dart';

/// Database lokal (SQLite) supaya data tetap bisa dibuka tanpa internet.
class LocalDbService extends GetxService {
  late Database _db;

  static const _buatTabelPelanggan = '''
    CREATE TABLE pelanggan (
      id TEXT PRIMARY KEY,
      uid TEXT NOT NULL,
      nama TEXT NOT NULL,
      no_hp TEXT,
      jumlah_hutang INTEGER NOT NULL DEFAULT 0,
      tanggal_masuk INTEGER,
      tanggal_tenggat INTEGER,
      catatan TEXT,
      hutang_sebelum_lunas INTEGER NOT NULL DEFAULT 0
    )
  ''';

  Future<LocalDbService> init() async {
    final path = join(await getDatabasesPath(), 'utang_warung.db');
    _db = await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) => db.execute(_buatTabelPelanggan),
      onUpgrade: (db, oldVersion, newVersion) async {
        // Tabel ini hanya salinan Firestore, jadi aman dibuat ulang
        await db.execute('DROP TABLE IF EXISTS pelanggan');
        await db.execute(_buatTabelPelanggan);
      },
    );
    return this;
  }

  Future<List<Pelanggan>> getPelanggan(String uid) async {
    final rows = await _db.query(
      'pelanggan',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'nama',
    );
    return rows.map(Pelanggan.fromSql).toList();
  }

  /// Ganti seluruh salinan lokal dengan data terbaru dari Firestore.
  Future<void> replacePelanggan(String uid, List<Pelanggan> list) async {
    await _db.transaction((txn) async {
      await txn.delete('pelanggan', where: 'uid = ?', whereArgs: [uid]);
      final batch = txn.batch();
      for (final p in list) {
        batch.insert('pelanggan', p.toSql(uid));
      }
      await batch.commit(noResult: true);
    });
  }
}
