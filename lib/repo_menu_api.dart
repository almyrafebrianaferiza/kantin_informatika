
import 'galat_api.dart';
import 'sumber_lokal.dart';
import 'api_service.dart';
import 'hasil_menu.dart';
import 'repo_menu.dart';

class RepositoriMenuApi implements RepositoriMenu {
  RepositoriMenuApi({
    required this._layanan,
    required this._lokal,
  });

  final LayananApi _layanan;
  final SumberLokalMenu _lokal;

  @override
  Future<HasilMenu> ambilMenu() async {
    final cadangan = await _lokal.bacaMenu();

    try {
      final daftar = await _layanan.ambilMenu();

      // Jangan mengganti data lama dengan daftar kosong.
      if (daftar.isEmpty && cadangan.isNotEmpty) {
        return HasilMenu(
          daftar: cadangan,
          dariCache: true,
          diperbaruiPada: await _lokal.waktuPembaruan(),
        );
      }

      await _lokal.simpanMenu(daftar);

      return HasilMenu(
        daftar: daftar,
        dariCache: false,
      );
    } on GagalJaringan {
      if (cadangan.isEmpty) rethrow;

      return HasilMenu(
        daftar: cadangan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }
  }

  @override
  Stream<HasilMenu> pantauMenu() async* {
    // 1. Ambil data lokal terlebih dahulu.
    final simpanan = await _lokal.bacaMenu();

    if (simpanan.isNotEmpty) {
      yield HasilMenu(
        daftar: simpanan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }

    try {
      // 2. Ambil data terbaru dari server.
      final segar = await _layanan.ambilMenu();

      // 3. Jangan mengganti data cache dengan daftar kosong.
      if (segar.isEmpty && simpanan.isNotEmpty) {
        return;
      }

      // 4. Simpan data terbaru.
      await _lokal.simpanMenu(segar);

      // 5. Tampilkan data terbaru dari server.
      yield HasilMenu(
        daftar: segar,
        dariCache: false,
      );
    } on GagalJaringan {
      // Jika server tidak tersedia, gunakan data lokal.
      if (simpanan.isEmpty) rethrow;
    }
  }
}
