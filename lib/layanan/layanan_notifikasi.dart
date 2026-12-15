import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

final kunciNavigasi = GlobalKey<NavigatorState>();
final kunciSnackbar = GlobalKey<ScaffoldMessengerState>();

Future<String?> siapkanNotifikasi() async {
  if (Firebase.apps.isEmpty) {
    debugPrint('Firebase belum terinisialisasi, lewati siapkanNotifikasi.');
    return null;
  }

  final fcm = FirebaseMessaging.instance;

  // Android 13+ dan iOS: muncul dialog izin notifikasi
  final izin = await fcm.requestPermission();
  if (izin.authorizationStatus == AuthorizationStatus.denied) {
    debugPrint('Izin notifikasi ditolak');
    return null; // aplikasi tetap jalan tanpa notifikasi
  }

  // Modul 4 LKM menggunakan getToken() untuk mengambil token perangkat FCM.
  // ignore: deprecated_member_use
  final token = await fcm.getToken();
  debugPrint('TOKEN FCM: $token');
  return token;
}

void dengarkanNotifikasi() {
  if (Firebase.apps.isEmpty) return;

  // 1. Aplikasi sedang dibuka: tampilkan sendiri
  FirebaseMessaging.onMessage.listen((pesan) {
    kunciSnackbar.currentState?.showSnackBar(
      SnackBar(content: Text(pesan.notification?.body ?? '')),
    );
  });

  // 2. Notifikasi diketuk saat aplikasi di latar
  FirebaseMessaging.onMessageOpenedApp.listen(_bukaPesanan);

  // 3. Notifikasi diketuk saat aplikasi tertutup
  FirebaseMessaging.instance.getInitialMessage().then((pesan) {
    if (pesan != null) _bukaPesanan(pesan);
  });
}

void _bukaPesanan(RemoteMessage pesan) {
  final id = pesan.data['id_pesanan'];
  kunciNavigasi.currentState?.pushNamed('/pesanan', arguments: id);
}
