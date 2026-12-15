class Pesanan {
  const Pesanan({
    required this.id,
    required this.namaPembeli,
    required this.total,
    this.catatan,
    this.status,
  });

  final int id;
  final String namaPembeli;
  final String? catatan;
  final int total;
  final String? status;

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    return Pesanan(
      id: (json['id'] as num).toInt(),
      namaPembeli: json['nama_pembeli'] as String,
      catatan: json['catatan'] as String?,
      total: (json['total'] as num).toInt(),
      status: json['status'] as String?,
    );
  }
}