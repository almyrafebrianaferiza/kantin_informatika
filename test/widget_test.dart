import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/draft_pesanan.dart';
import 'package:kantin_informatika/item_antrean.dart';
import 'package:kantin_informatika/kunci_idempoten.dart';

void main() {
  test('DraftPesanan toJson dan fromJson mempertahankan data', () {
    final draft = DraftPesanan(
      namaPembeli: 'Budi',
      catatan: 'Pedas sedang',
      item: [
        ItemDraft(menuId: 1, porsi: 2),
        ItemDraft(menuId: 3, porsi: 1),
      ],
    );

    final hasil = DraftPesanan.fromJson(draft.toJson());
    expect(hasil.namaPembeli, 'Budi');
    expect(hasil.catatan, 'Pedas sedang');
    expect(hasil.item.length, 2);
    expect(hasil.item[0].menuId, 1);
    expect(hasil.item[0].porsi, 2);
  });

  test('ItemAntrean.dariBaris membaca status dan pesan galat', () {
    final muatan = jsonEncode({
      'nama_pembeli': 'Siti',
      'catatan': null,
      'item': [
        {'menu_id': 2, 'porsi': 1},
      ],
    });

    final item = ItemAntrean.dariBaris({
      'id': 7,
      'kunci_idempoten': 'kantin-123',
      'muatan': muatan,
      'status': 'gagal',
      'percobaan': 2,
      'pesan_galat': 'Stok habis',
      'dibuat_pada': 1700000000000,
    });

    expect(item.id, 7);
    expect(item.kunciIdempoten, 'kantin-123');
    expect(item.status, 'gagal');
    expect(item.percobaan, 2);
    expect(item.pesanGalat, 'Stok habis');
    expect(item.ringkasan, 'Siti · 1 item');
  });

  test('buatKunciIdempoten menghasilkan kunci unik', () {
    final k1 = buatKunciIdempoten();
    final k2 = buatKunciIdempoten();

    expect(k1, isNotEmpty);
    expect(k2, isNotEmpty);
    expect(k1, isNot(equals(k2)));
  });
}
