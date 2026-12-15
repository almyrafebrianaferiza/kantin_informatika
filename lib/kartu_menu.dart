import 'package:flutter/material.dart';

import 'menu.dart';
import 'halaman_rinci_menu.dart';

class KartuMenu extends StatelessWidget {
  const KartuMenu({
    super.key,
    required this.nama,
    required this.kategori,
    required this.harga,
  });

  final String nama;
  final String kategori;
  final int harga;

  @override
  Widget build(BuildContext context) {
    debugPrint('membangun kartu: $nama');

    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Kartu menu dipilih')));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD8E0EC)),
        ),
        child: Row(
          children: [
            Icon(
              kategori.toLowerCase() == 'minuman'
                  ? Icons.local_cafe
                  : Icons.restaurant,
              size: 36,
              color: Colors.teal,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(kategori),
                  const SizedBox(height: 4),
                  Text(
                    'Rp${harga.toString()}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KartuMenuPetak extends StatelessWidget {
  const KartuMenuPetak({super.key, required this.menu});

  final Menu menu;

  @override
  Widget build(BuildContext context) {
    debugPrint('membangun kartu petak: ${menu.nama}');

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) {
              return HalamanRinciMenu(menu: menu);
            },
          ),
        );
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                menu.kategori.toLowerCase() == 'minuman'
                    ? Icons.local_cafe
                    : Icons.restaurant,
                size: 28,
              ),
              Text(
                menu.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('Rp${menu.harga}'),
            ],
          ),
        ),
      ),
    );
  }
}
