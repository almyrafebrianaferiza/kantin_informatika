import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Berkas sementara agar proyek tetap terkompilasi sebelum menjalankan
/// perintah `flutterfire configure` dengan proyek Firebase Anda sendiri.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'DefaultFirebaseOptions belum dikonfigurasi. '
      'Jalankan `flutterfire configure` untuk menghasilkan konfigurasi Firebase proyek Anda.',
    );
  }
}
