import 'package:flutter/foundation.dart';

import 'item_keranjang.dart';
import 'menu.dart';

class KeranjangState extends ChangeNotifier {
  static const int batasPorsiPerMenu = 10;
  final Map<int, ItemKeranjang> _items = {};

  List<ItemKeranjang> get items =>
      List<ItemKeranjang>.unmodifiable(_items.values);

  int get jumlahJenis => _items.length;

  int get totalPorsi =>
      _items.values.fold(0, (total, item) => total + item.jumlah);

  int get totalHarga =>
      _items.values.fold(0, (total, item) => total + item.subtotal);

  int jumlahUntuk(int menuId) => _items[menuId]?.jumlah ?? 0;

  // null berarti berhasil; String berisi alasan penolakan.
  String? tambah(Menu menu, {int jumlah = 1}) {
    if (!menu.tersedia) {
      return 'Menu sedang habis.';
    }
    if (jumlah < 1 || jumlah > batasPorsiPerMenu) {
      return 'Tambahan harus 1 sampai $batasPorsiPerMenu porsi.';
    }

    final lama = _items[menu.id];
    final jumlahBaru = (lama?.jumlah ?? 0) + jumlah;
    if (jumlahBaru > batasPorsiPerMenu) {
      return 'Maksimal $batasPorsiPerMenu porsi per menu di keranjang.';
    }

    _items[menu.id] = ItemKeranjang(
      menu: lama?.menu ?? menu,
      jumlah: jumlahBaru,
    );
    notifyListeners();
    return null;
  }

  void kurangi(int menuId) {
    final lama = _items[menuId];
    if (lama == null) return;

    if (lama.jumlah == 1) {
      _items.remove(menuId);
    } else {
      _items[menuId] = ItemKeranjang(menu: lama.menu, jumlah: lama.jumlah - 1);
    }
    notifyListeners();
  }

  void hapus(int menuId) {
    if (_items.remove(menuId) != null) {
      notifyListeners();
    }
  }

  void kosongkan() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
