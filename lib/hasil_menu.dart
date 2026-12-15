import 'menu.dart';
 
class HasilMenu {
  const HasilMenu({
    required this.daftar,
    required this.dariCache,
    this.diperbaruiPada,
  });
 
  final List<Menu> daftar;
  final bool dariCache;
  final DateTime? diperbaruiPada;
}
