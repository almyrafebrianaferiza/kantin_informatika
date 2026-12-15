import 'dart:convert';
import '../draft_pesanan.dart';
import '../item_antrean.dart';
import '../basis_lokal.dart';
 
class SumberLokalPesanan {
  Future<void> antrekan({
    required String kunci,
    required DraftPesanan draft,
  }) async {
    final db = await BasisDataLokal.buka();
    await db.insert('antrean_pesanan', {
      'kunci_idempoten': kunci,
      'muatan': jsonEncode(draft.toJson()),
      'status': 'menunggu',
      'percobaan': 0,
      'dibuat_pada': DateTime.now().millisecondsSinceEpoch,
    });
  }
 
  Future<List<ItemAntrean>> ambilAntreanMenunggu() async {
    final db = await BasisDataLokal.buka();
    final baris = await db.query(
      'antrean_pesanan',
      where: 'status = ?',
      whereArgs: ['menunggu'],
      orderBy: 'dibuat_pada ASC',
    );
    return baris.map(ItemAntrean.dariBaris).toList();
  }

  /// Mengambil pesanan lokal yang masih menunggu terkirim atau gagal permanen
  /// agar tetap terlihat oleh pengguna di halaman riwayat.
  Future<List<ItemAntrean>> ambilAntreanTampil() async {
    final db = await BasisDataLokal.buka();
    final baris = await db.query(
      'antrean_pesanan',
      where: 'status IN (?, ?)',
      whereArgs: ['menunggu', 'gagal'],
      orderBy: 'dibuat_pada DESC',
    );
    return baris.map(ItemAntrean.dariBaris).toList();
  }

  Future<void> hapusAntrean(int id) async {
    final db = await BasisDataLokal.buka();
    await db.delete(
      'antrean_pesanan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
 
  Future<void> tandaiTerkirim(int id) => _ubah(id, {'status': 'terkirim'});
 
  Future<void> tandaiGagal(int id, String pesan) => _ubah(
        id,
        {'status': 'gagal', 'pesan_galat': pesan},
      );
 
  Future<void> naikkanPercobaan(int id) async {
    final db = await BasisDataLokal.buka();
    await db.rawUpdate(
      'UPDATE antrean_pesanan '
      'SET percobaan = percobaan + 1 WHERE id = ?',
      [id],
    );
  }
 
  Future<void> _ubah(int id, Map<String, Object?> nilai) async {
    final db = await BasisDataLokal.buka();
    await db.update(
      'antrean_pesanan',
      nilai,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
