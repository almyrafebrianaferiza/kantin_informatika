import 'dart:math';

/// Menghasilkan kunci idempoten unik di sisi klien untuk mencegah pesanan ganda.
String buatKunciIdempoten() {
  final acak = Random.secure();
  final waktu = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
  final bagian = List.generate(
    4,
    (_) => acak.nextInt(0x10000).toRadixString(16).padLeft(4, '0'),
  ).join('-');
  return 'kantin-$waktu-$bagian';
}
