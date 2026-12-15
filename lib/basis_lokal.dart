
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class BasisDataLokal {
  static Database? _db;

  static Future<Database> buka() async {
    if (_db != null) return _db!;

    final folder = await getDatabasesPath();

    _db = await openDatabase(
      p.join(folder, 'kantin.db'),
      version: 2,
      onCreate: (db, versi) async {
        await _buatTabelMenu(db);
        await _buatTabelAntrean(db);
      },
      onUpgrade: (db, lama, baru) async {
        if (lama < 2) {
          await _buatTabelAntrean(db);
        }
      },
    );

    return _db!;
  }

  static Future<void> _buatTabelMenu(Database db) async {
    await db.execute('''
      CREATE TABLE menu (
        id INTEGER PRIMARY KEY,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        kategori TEXT NOT NULL,
        tersedia INTEGER NOT NULL,
        catatan TEXT,
        diperbarui_pada INTEGER NOT NULL
      )
    ''');
  }

  static Future<void> _buatTabelAntrean(Database db) async {
    await db.execute('''
      CREATE TABLE antrean_pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kunci_idempoten TEXT NOT NULL UNIQUE,
        muatan TEXT NOT NULL,
        status TEXT NOT NULL,
        percobaan INTEGER NOT NULL DEFAULT 0,
        pesan_galat TEXT,
        dibuat_pada INTEGER NOT NULL
      )
    ''');
  }
}
