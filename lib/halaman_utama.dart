import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'halaman_keranjang.dart';
import 'halaman_riwayat.dart';
import 'layanan/layanan_notifikasi.dart';
import 'lencana_keranjang.dart';
import 'main.dart';
import 'provider_menu.dart';
import 'provider_pesanan.dart';

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama>
    with WidgetsBindingObserver {
  int _indeksTab = 0;
  Timer? _timerSinkron;
  late final List<Widget> _isiTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    siapkanNotifikasi();
    dengarkanNotifikasi();

    _isiTab = [
      const HalamanMenu(),
      const HalamanKeranjang(),
      HalamanRiwayat(
        onBukaKeranjang: () {
          setState(() {
            _indeksTab = 1;
          });
        },
      ),
      const Center(child: Text('Halaman akun')),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _jalankanSinkronisasi();
      }
    });

    // Mencoba ulang antrean tertunda secara berkala saat aplikasi aktif.
    _timerSinkron = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      final providerPesanan = context.read<ProviderPesanan>();
      if (providerPesanan.jumlahMenunggu > 0) {
        _jalankanSinkronisasi(segarkanMenu: true);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _jalankanSinkronisasi(segarkanMenu: true);
    }
  }

  Future<void> _jalankanSinkronisasi({bool segarkanMenu = false}) async {
    final providerPesanan = context.read<ProviderPesanan>();
    final ringkasan = await providerPesanan.sinkronkan();
    if (!mounted) return;

    if (segarkanMenu) {
      context.read<ProviderMenu>().muat();
    }

    if (ringkasan.terkirim > 0 || ringkasan.gagal > 0) {
      if (!segarkanMenu) {
        context.read<ProviderMenu>().muat();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sinkronisasi: ${ringkasan.terkirim} terkirim, '
            '${ringkasan.gagal} gagal, ${ringkasan.ditunda} ditunda.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timerSinkron?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jumlahAntrean = context.select<ProviderPesanan, int>(
      (p) => p.antrean.length,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kantin Informatika'),
        backgroundColor: const Color.fromARGB(255, 5, 43, 105),
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Buka menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),

      // Drawer / menu samping
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color.fromARGB(255, 5, 43, 105)),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Kantin Informatika',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Menu Beranda
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Beranda'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _indeksTab = 0;
                });
              },
            ),

            // Menu Riwayat
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Riwayat Pesanan'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _indeksTab = 2;
                });
              },
            ),

            // Menu Foto Menu (LKM 12 Modul 1)
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Foto Menu'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/foto-menu');
              },
            ),

            // Menu Cek Lokasi (LKM 12 Modul 2 & 3)
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Cek Lokasi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/lokasi');
              },
            ),

            // Menu Tentang
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/tentang');
              },
            ),
          ],
        ),
      ),

      // IndexedStack mempertahankan state setiap halaman
      body: IndexedStack(index: _indeksTab, children: _isiTab),

      // Navigasi bagian bawah
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (indeks) {
          setState(() {
            _indeksTab = indeks;
          });
          if (indeks == 2) {
            context.read<ProviderPesanan>().muat();
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          const NavigationDestination(
            icon: LencanaKeranjang(),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: jumlahAntrean,
              isLabelVisible: jumlahAntrean > 0,
              child: const Icon(Icons.receipt_long),
            ),
            label: 'Riwayat',
          ),
          const NavigationDestination(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}
