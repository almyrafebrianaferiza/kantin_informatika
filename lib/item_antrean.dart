import 'dart:convert';
import 'draft_pesanan.dart';
 
class ItemAntrean {
  ItemAntrean({
    required this.id,
    required this.kunciIdempoten,
    required this.draft,
    required this.percobaan,
    required this.dibuatPada,
    this.status = 'menunggu',
    this.pesanGalat,
  });

  final int id;
  final String kunciIdempoten;
  final DraftPesanan draft;
  final int percobaan;
  final DateTime dibuatPada;
  final String status;
  final String? pesanGalat;

  String get ringkasan =>
      '${draft.namaPembeli} · ${draft.item.length} item';

  static ItemAntrean dariBaris(Map<String, Object?> b) {
    final muatan = jsonDecode(b['muatan'] as String) as Map<String, dynamic>;

    return ItemAntrean(
      id: b['id'] as int,
      kunciIdempoten: b['kunci_idempoten'] as String,
      draft: DraftPesanan.fromJson(muatan),
      percobaan: b['percobaan'] as int,
      dibuatPada: DateTime.fromMillisecondsSinceEpoch(
        b['dibuat_pada'] as int,
      ),
      status: (b['status'] as String?) ?? 'menunggu',
      pesanGalat: b['pesan_galat'] as String?,
    );
  }
}