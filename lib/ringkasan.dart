class Ringkasan {
  const Ringkasan({
    required this.terkirim,
    required this.gagal,
    required this.ditunda,
  });
 
  const Ringkasan.kosong()
      : terkirim = 0, gagal = 0, ditunda = 0;
 
  final int terkirim;   // sudah sah di server
  final int gagal;      // ditolak permanen
  final int ditunda;    // masih di antrean
}
