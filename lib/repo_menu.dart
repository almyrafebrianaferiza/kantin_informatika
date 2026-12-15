import 'hasil_menu.dart';
 
abstract interface class RepositoriMenu {
  Future<HasilMenu> ambilMenu();
  Stream<HasilMenu> pantauMenu();
}
