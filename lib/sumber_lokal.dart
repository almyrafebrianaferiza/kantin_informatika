
import 'menu.dart';
import 'basis_lokal.dart';

class SumberLokalMenu {
  // Menyimpan daftar menu ke database lokal
  Future<void> simpanMenu(List<Menu> daftar) async {
    // Perlindungan: jangan hapus data lama jika API mengirim daftar kosong.
    if (daftar.isEmpty) {
      return;
    }

    final db = await BasisDataLokal.buka();
    final waktu = DateTime.now().millisecondsSinceEpoch;

    final batch = db.batch();

    // Menghapus data lama hanya jika data baru tersedia.
    batch.delete('menu');

    for (final m in daftar) {
      batch.insert('menu', {
        'id': m.id,
        'nama': m.nama,
        'harga': m.harga,
        'kategori': m.kategori,
        'tersedia': m.tersedia ? 1 : 0,
        'catatan': m.catatan,
        'diperbarui_pada': waktu,
      });
    }

    await batch.commit(noResult: true);
  }

  // Membaca daftar menu dari database lokal
  Future<List<Menu>> bacaMenu() async {
    final db = await BasisDataLokal.buka();

    final baris = await db.query(
      'menu',
      orderBy: 'kategori, nama',
    );

    return baris.map(_dariBaris).toList();
  }

  // Mengambil waktu terakhir data disimpan
  Future<DateTime?> waktuPembaruan() async {
    final db = await BasisDataLokal.buka();

    final hasil = await db.query(
      'menu',
      columns: ['diperbarui_pada'],
      limit: 1,
    );

    if (hasil.isEmpty) return null;

    return DateTime.fromMillisecondsSinceEpoch(
      hasil.first['diperbarui_pada'] as int,
    );
  }

  // Mengubah baris database menjadi objek Menu
  Menu _dariBaris(Map<String, Object?> b) {
    return Menu(
      id: b['id'] as int,
      nama: b['nama'] as String,
      harga: b['harga'] as int,
      kategori: b['kategori'] as String,
      tersedia: (b['tersedia'] as int) == 1,
      catatan: b['catatan'] as String?,
    );
  }
}
