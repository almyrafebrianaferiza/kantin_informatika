class DraftPesanan {
  DraftPesanan({required this.namaPembeli, required this.item, this.catatan});

  final String namaPembeli;
  final String? catatan;
  final List<ItemDraft> item;

  Map<String, dynamic> toJson() => {
    'nama_pembeli': namaPembeli,
    'catatan': catatan,
    'item': item.map((e) => e.toJson()).toList(),
  };

  factory DraftPesanan.fromJson(Map<String, dynamic> json) {
    final daftarItem = json['item'] as List<dynamic>? ?? const [];
    return DraftPesanan(
      namaPembeli: json['nama_pembeli'] as String,
      catatan: json['catatan'] as String?,
      item: daftarItem
          .map((e) => ItemDraft.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ItemDraft {
  ItemDraft({required this.menuId, required this.porsi});

  final int menuId;
  final int porsi;

  Map<String, dynamic> toJson() => {'menu_id': menuId, 'porsi': porsi};

  factory ItemDraft.fromJson(Map<String, dynamic> json) {
    return ItemDraft(
      menuId: (json['menu_id'] as num).toInt(),
      porsi: (json['porsi'] as num).toInt(),
    );
  }
}