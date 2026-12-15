import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'konfigurasi.dart';

Future<void> ujiJaringan() async {
  final alamat = Uri.parse('$alamatDasar/api/menu');
  final tanggapan = await http.get(alamat);

  debugPrint('STATUS : ${tanggapan.statusCode}');
  debugPrint('TUBUH  : ${tanggapan.body}');
}
