import 'dart:convert';

import 'package:http/http.dart' as http;

import 'konfigurasi.dart';
import 'menu.dart';

class LayananApi {
  Future<List<Menu>> ambilMenu() async {
    // Menentukan alamat endpoint API menu
    final alamat = Uri.parse('$alamatDasar/api/menu');

    // Mengirim permintaan GET ke server
    final tanggapan = await http.get(
      alamat,
      headers: {'Accept': 'application/json'},
    );

    // Memeriksa status respons dari server
    if (tanggapan.statusCode != 200) {
      throw Exception('Server menjawab ${tanggapan.statusCode}');
    }

    // Mengubah respons JSON menjadi Map
    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;

    // Mengambil data menu dari respons API
    final data = tubuh['data'] as List<dynamic>;

    // Mengubah JSON menjadi objek Menu
    return data.map((e) => Menu.fromJson(e as Map<String, dynamic>)).toList();
  }
}
