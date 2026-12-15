import 'menu.dart';

class ItemKeranjang {
  const ItemKeranjang({required this.menu, required this.jumlah});

  final Menu menu;
  final int jumlah;

  int get subtotal => menu.harga * jumlah;
}
