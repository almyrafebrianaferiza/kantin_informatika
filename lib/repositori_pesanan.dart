import 'draft_pesanan.dart';
import 'hasil_kirim.dart';
 
abstract interface class RepositoriPesanan {
  Future<HasilKirim> buatPesanan(DraftPesanan draft);
}