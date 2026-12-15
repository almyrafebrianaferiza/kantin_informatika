import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'konfigurasi.dart';
import 'galat_api.dart';
import 'menu.dart';
import 'draft_pesanan.dart';
import 'pesanan.dart';

class LayananApi {
  LayananApi({this._client});

  final http.Client? _client;

  Future<List<Menu>> ambilMenu() async {
    final alamat = Uri.parse('$alamatDasar/api/menu');
    final tanggapan = await _kirim(
      () =>
          _client?.get(alamat, headers: {'Accept': 'application/json'}) ??
          http.get(alamat, headers: {'Accept': 'application/json'}),
    );

    debugPrint('STATUS API: ${tanggapan.statusCode}');
    debugPrint('RESPONS API: ${tanggapan.body}');

    if (tanggapan.statusCode != 200) {
      _lemparGalat(tanggapan);
    }

    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    final data = tubuh['data'] as List<dynamic>;

    return data.map((e) => Menu.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Pesanan>> ambilRiwayatPesanan() async {
    final alamat = Uri.parse('$alamatDasar/api/pesanan');
    final tanggapan = await _kirim(
      () =>
          _client?.get(alamat, headers: {'Accept': 'application/json'}) ??
          http.get(alamat, headers: {'Accept': 'application/json'}),
    );

    if (tanggapan.statusCode != 200) {
      _lemparGalat(tanggapan);
    }

    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    final data = tubuh['data'] as List<dynamic>;

    return data
        .map((e) => Pesanan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Pesanan> kirimPesanan(
    DraftPesanan draft, {
    required String kunciIdempoten,
  }) async {
    final alamat = Uri.parse('$alamatDasar/api/pesanan');
    final tanggapan = await _kirim(
      () =>
          _client?.post(
            alamat,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'X-Kunci-Idempoten': kunciIdempoten,
            },
            body: jsonEncode(draft.toJson()),
          ) ??
          http.post(
            alamat,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'X-Kunci-Idempoten': kunciIdempoten,
            },
            body: jsonEncode(draft.toJson()),
          ),
    );

    if (tanggapan.statusCode == 200 || tanggapan.statusCode == 201) {
      final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
      return Pesanan.fromJson(tubuh['data'] as Map<String, dynamic>);
    }

    _lemparGalat(tanggapan);
  }

  Never _lemparGalat(http.Response tanggapan) {
    late final Map<String, dynamic> tubuh;
    try {
      tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    } catch (_) {
      throw GagalServer(tanggapan.statusCode, 'Tanggapan server tidak terbaca');
    }

    final pesan = tubuh['message'] as String? ?? 'Galat di server';

    switch (tanggapan.statusCode) {
      case 422:
        final mentah =
            tubuh['errors'] as Map<String, dynamic>? ??
            const <String, dynamic>{};
        throw GagalValidasi(
          mentah.map(
            (kolom, daftar) => MapEntry(
              kolom,
              (daftar as List).map((e) => e.toString()).toList(),
            ),
          ),
        );
      case 409:
        throw GagalKonflik(pesan);
      default:
        throw GagalServer(tanggapan.statusCode, pesan);
    }
  }

  Future<http.Response> _kirim(Future<http.Response> Function() aksi) async {
    try {
      return await aksi().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw GagalJaringan('Tidak ada sambungan ke server');
    } on TimeoutException {
      throw GagalJaringan('Server tidak menjawab dalam 10 detik');
    } on http.ClientException {
      throw GagalJaringan('Sambungan terputus');
    }
  }
}