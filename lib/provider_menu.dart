
import 'package:flutter/material.dart';

import 'galat_api.dart';
import 'menu.dart';
import 'sumber_lokal.dart';
import 'api_service.dart';
import 'repo_menu_api.dart';

class ProviderMenu extends ChangeNotifier {
  KeadaanMuat _keadaan = KeadaanMuat.awal;

  List<Menu> _daftar = const [];

  String? _pesanGalat;

  bool _dariCache = false;

  DateTime? _diperbaruiPada;

  KeadaanMuat get keadaan => _keadaan;
  List<Menu> get daftar => _daftar;
  String? get pesanGalat => _pesanGalat;
  bool get dariCache => _dariCache;
  DateTime? get diperbaruiPada => _diperbaruiPada;

  final RepositoriMenuApi _repositori;

  ProviderMenu({
    LayananApi? layanan,
    SumberLokalMenu? lokal,
  }) : _repositori = RepositoriMenuApi(
          layanan: layanan ?? LayananApi(),
          lokal: lokal ?? SumberLokalMenu(),
        );

  Future<void> muat() async {
    _keadaan = KeadaanMuat.memuat;
    _pesanGalat = null;

    notifyListeners();

    try {
      // Strategi cache-first Modul 7
      await for (final hasil in _repositori.pantauMenu()) {
        _daftar = hasil.daftar;
        _dariCache = hasil.dariCache;
        _diperbaruiPada = hasil.diperbaruiPada;

        _keadaan = KeadaanMuat.berhasil;

        notifyListeners();
      }
    } on GagalApi catch (e) {
      _pesanGalat = e.pesan;
      _keadaan = KeadaanMuat.gagal;

      notifyListeners();
    }
  }
}

enum KeadaanMuat {
  awal,
  memuat,
  berhasil,
  gagal,
}
