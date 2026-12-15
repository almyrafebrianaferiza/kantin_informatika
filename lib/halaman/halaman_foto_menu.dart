import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class HalamanFotoMenu extends StatefulWidget {
  const HalamanFotoMenu({super.key});

  @override
  State<HalamanFotoMenu> createState() => _HalamanFotoMenuState();
}

class _HalamanFotoMenuState extends State<HalamanFotoMenu> {
  final _pemilih = ImagePicker();
  Uint8List? _bytesFoto;
  int? _ukuranKb;

  Future<void> _ambilFoto(ImageSource sumber) async {
    final foto = await _pemilih.pickImage(
      source: sumber,
      maxWidth: 1024, // perkecil lebar foto
      imageQuality: 70, // kualitas JPEG 0-100
    );
    if (foto == null) return; // pengguna menekan batal

    final bytes = await foto.readAsBytes();
    if (!mounted) return;
    setState(() {
      _bytesFoto = bytes;
      _ukuranKb = bytes.length ~/ 1024;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto Menu')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: _bytesFoto == null
                  ? const Center(child: Text('Belum ada foto'))
                  : Image.memory(_bytesFoto!, fit: BoxFit.contain),
            ),
            if (_ukuranKb != null) Text('Ukuran: $_ukuranKb KB'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _ambilFoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _ambilFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
