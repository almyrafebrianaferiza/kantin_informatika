import 'lokal/sumber_lokal_pesanan.dart';
import 'galat_api.dart';
import 'api_service.dart';
import 'ringkasan.dart';
 
class PengirimAntrean {
  PengirimAntrean({
    required this._layanan,
    required this._lokal,
  });
 
  final LayananApi _layanan;
  final SumberLokalPesanan _lokal;
  bool _sedangJalan = false;
 
  Future<Ringkasan> jalankan() async {
    if (_sedangJalan) return const Ringkasan.kosong();
    _sedangJalan = true;
 
    var terkirim = 0;
    var gagal = 0;
    var ditunda = 0;
 
    try {
      final antrean = await _lokal.ambilAntreanMenunggu();
 
      for (final item in antrean) {
        try {
          await _layanan.kirimPesanan(
            item.draft,
            kunciIdempoten: item.kunciIdempoten,
          );
          await _lokal.tandaiTerkirim(item.id);
          terkirim++;
        } on GagalJaringan {
          await _lokal.naikkanPercobaan(item.id);
          ditunda++;
          break;   // jaringan mati, sisanya percuma dicoba
        } on GagalServer {
          await _lokal.naikkanPercobaan(item.id);
          ditunda++;
          break;   // server rusak, ini sementara
        } on GagalApi catch (e) {
          // sisanya: GagalValidasi dan GagalKonflik
          await _lokal.tandaiGagal(item.id, e.pesan);
          gagal++;
        }
      }
    } finally {
      _sedangJalan = false;
    }
 
    return Ringkasan(
      terkirim: terkirim,
      gagal: gagal,
      ditunda: ditunda,
    );
  }
}
