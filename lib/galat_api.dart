sealed class GagalApi implements Exception {
  GagalApi(this.pesan);

  final String pesan;
}

class GagalJaringan extends GagalApi {
  GagalJaringan(super.pesan);
}

class GagalValidasi extends GagalApi {
  GagalValidasi(this.kolom) : super('Periksa kembali isian Anda');

  final Map<String, List<String>> kolom;
}

class GagalKonflik extends GagalApi {
  GagalKonflik(super.pesan);
}

class GagalServer extends GagalApi {
  GagalServer(this.kode, super.pesan);

  final int kode;
}
