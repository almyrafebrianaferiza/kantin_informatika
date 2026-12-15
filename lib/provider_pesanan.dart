import 'package:flutter/material.dart';

import 'api_service.dart';
import 'draft_pesanan.dart';
import 'galat_api.dart';
import 'hasil_kirim.dart';
import 'item_antrean.dart';
import 'lokal/sumber_lokal_pesanan.dart';
import 'pengirim_antrean.dart';
import 'pesanan.dart';
import 'repositori_pesanan.dart';
import 'repositori_pesanan_api.dart';
import 'ringkasan.dart';

class ProviderPesanan extends ChangeNotifier {
  ProviderPesanan({
    LayananApi? layanan,
    SumberLokalPesanan? lokal,
    RepositoriPesanan? repositori,
    PengirimAntrean? pengirim,
  })  : _layanan = layanan ?? LayananApi(),
        _lokal = lokal ?? SumberLokalPesanan(),
        _repositori = repositori ??
            RepositoriPesananApi(
              layanan: layanan ?? LayananApi(),
              lokal: lokal ?? SumberLokalPesanan(),
            ),
        _pengirim = pengirim ??
            PengirimAntrean(
              layanan: layanan ?? LayananApi(),
              lokal: lokal ?? SumberLokalPesanan(),
            );

  final LayananApi _layanan;
  final SumberLokalPesanan _lokal;
  final RepositoriPesanan _repositori;
  final PengirimAntrean _pengirim;

  List<ItemAntrean> _antrean = const [];
  List<Pesanan> _riwayat = const [];
  bool _sedangMemuat = false;
  bool _sedangMengirim = false;
  bool _sedangSinkron = false;
  String? _pesanGalatRiwayat;

  List<ItemAntrean> get antrean => _antrean;
  List<Pesanan> get riwayat => _riwayat;
  bool get sedangMemuat => _sedangMemuat;
  bool get sedangMengirim => _sedangMengirim;
  bool get sedangSinkron => _sedangSinkron;
  String? get pesanGalatRiwayat => _pesanGalatRiwayat;

  int get jumlahMenunggu =>
      _antrean.where((item) => item.status == 'menunggu').length;

  int get jumlahGagal =>
      _antrean.where((item) => item.status == 'gagal').length;

  Future<void> muat() async {
    _sedangMemuat = true;
    _pesanGalatRiwayat = null;
    notifyListeners();

    try {
      _antrean = await _lokal.ambilAntreanTampil();
      notifyListeners();

      try {
        _riwayat = await _layanan.ambilRiwayatPesanan();
      } on GagalApi catch (e) {
        _pesanGalatRiwayat = e.pesan;
      }
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  Future<HasilKirim> buatPesanan(DraftPesanan draft) async {
    _sedangMengirim = true;
    notifyListeners();

    try {
      final hasil = await _repositori.buatPesanan(draft);
      await muat();
      return hasil;
    } finally {
      _sedangMengirim = false;
      notifyListeners();
    }
  }

  Future<Ringkasan> sinkronkan() async {
    if (_sedangSinkron) return const Ringkasan.kosong();
    _sedangSinkron = true;
    notifyListeners();

    try {
      final ringkasan = await _pengirim.jalankan();
      await muat();
      return ringkasan;
    } finally {
      _sedangSinkron = false;
      notifyListeners();
    }
  }

  Future<void> hapusAntrean(int id) async {
    await _lokal.hapusAntrean(id);
    _antrean = await _lokal.ambilAntreanTampil();
    notifyListeners();
  }
}
