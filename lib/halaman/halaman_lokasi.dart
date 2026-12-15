import 'package:flutter/material.dart';

import '../layanan/layanan_lokasi.dart';

class HalamanLokasi extends StatefulWidget {
  const HalamanLokasi({super.key});

  @override
  State<HalamanLokasi> createState() => _HalamanLokasiState();
}

class _HalamanLokasiState extends State<HalamanLokasi> {
  String _info = 'Tekan tombol untuk mengecek lokasi';
  bool _memuat = false;

  Future<void> _cek() async {
    setState(() => _memuat = true);
    String hasil;
    try {
      final p = await ambilPosisi();
      hasil = 'Akurasi ${p.accuracy.round()} m\n${cekJangkauan(p)}';
    } on GagalLokasi catch (e) {
      hasil = e.pesan;
    }
    if (!mounted) return;
    setState(() {
      _info = hasil;
      _memuat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Lokasi')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_info, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _memuat ? null : _cek,
                child: Text(_memuat ? 'Mencari...' : 'Cek lokasi saya'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
