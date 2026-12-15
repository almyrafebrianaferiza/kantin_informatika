import 'pesanan.dart';
 
class HasilKirim {
  const HasilKirim._({this.pesanan, required this.diantrekan});
 
  factory HasilKirim.terkirim(Pesanan pesanan) =>
      HasilKirim._(pesanan: pesanan, diantrekan: false);
 
  factory HasilKirim.diantrekan() => const HasilKirim._(diantrekan: true);
 
  final Pesanan? pesanan;
  final bool diantrekan;
}
