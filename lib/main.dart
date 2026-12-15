import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'firebase_options.dart';
import 'halaman/halaman_foto_menu.dart';
import 'halaman/halaman_lokasi.dart';
import 'halaman/halaman_pesanan_notif.dart';
import 'layanan/layanan_notifikasi.dart';
import 'provider_menu.dart';
import 'provider_pesanan.dart';
import 'menu.dart';
import 'halaman_rinci_menu.dart';
import 'halaman_tentang.dart';
import 'halaman_utama.dart';
import 'keranjang_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase belum dikonfigurasi: $e');
  }

  // Menjalankan aplikasi dengan MultiProvider
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<KeranjangState>(
          create: (_) => KeranjangState(),
        ),
        ChangeNotifierProvider<ProviderMenu>(
          create: (_) => ProviderMenu()..muat(),
        ),
        ChangeNotifierProvider<ProviderPesanan>(
          create: (_) => ProviderPesanan()..muat(),
        ),
      ],
      child: const AplikasiKantin(),
    ),
  );
}

// Format harga Rupiah
String formatRupiah(int nilai) {
  final angka = nilai.toString();
  final hasil = StringBuffer();

  for (var i = 0; i < angka.length; i++) {
    final sisa = angka.length - i;
    hasil.write(angka[i]);

    if (sisa > 1 && sisa % 3 == 1) {
      hasil.write('.');
    }
  }

  return 'Rp${hasil.toString()}';
}

// Model data pesanan
class Pesanan {
  final String nama;
  final int porsi;

  const Pesanan({
    required this.nama,
    required this.porsi,
  });
}

// Konfigurasi aplikasi
class AplikasiKantin extends StatelessWidget {
  const AplikasiKantin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kantin Informatika',
      navigatorKey: kunciNavigasi,
      scaffoldMessengerKey: kunciSnackbar,

      initialRoute: '/',
      routes: {
        '/': (context) => const HalamanUtama(),
        '/tentang': (context) => const HalamanTentang(),
        '/foto-menu': (context) => const HalamanFotoMenu(),
        '/lokasi': (context) => const HalamanLokasi(),
        '/pesanan': (context) => const HalamanPesananNotif(),
      },

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
        useMaterial3: true,
      ),
    );
  }
}

// Halaman menu utama
class HalamanMenu extends StatefulWidget {
  const HalamanMenu({super.key});

  @override
  State<HalamanMenu> createState() => _HalamanMenuState();
}

class _HalamanMenuState extends State<HalamanMenu> {
  String _kategoriTerpilih = 'semua';

  bool _gunakanGrid = false;

  late final TextEditingController _kataKunci;

  final List<Pesanan> _daftarPesanan = [];

  @override
  void initState() {
    super.initState();
    _kataKunci = TextEditingController();
  }

  // Memuat ulang data melalui ProviderMenu
  Future<void> _muat() async {
    await context.read<ProviderMenu>().muat();
  }

  // Menampilkan keadaan memuat, galat, kosong, atau daftar menu.
  Widget _isiMenu(ProviderMenu provider, List<Menu> hasil) {
    if (provider.keadaan == KeadaanMuat.awal ||
        provider.keadaan == KeadaanMuat.memuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.keadaan == KeadaanMuat.gagal) {
      return KartuGalat(
        pesan: provider.pesanGalat ?? 'Gagal memuat menu',
        onCobaLagi: _muat,
      );
    }

    // Respons berhasil, tetapi server tidak memiliki data menu.
    if (provider.daftar.isEmpty) {
      return const PesanKosong(
        pesan: 'Belum ada menu hari ini',
      );
    }

    // Data tersedia, tetapi tidak ada yang cocok dengan pencarian/filter.
    if (hasil.isEmpty) {
      return const PesanKosong(
        pesan: 'Menu tidak ditemukan',
      );
    }

    return LayoutBuilder(
      builder: (context, batasan) {
        final lebarArea = batasan.maxWidth;

        final jumlahKolom = lebarArea < 360
            ? 1
            : lebarArea < 600
                ? 2
                : lebarArea < 900
                    ? 3
                    : 4;

        if (!_gunakanGrid) {
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: hasil.length,
            itemBuilder: (context, indeks) {
              final menu = hasil[indeks];

              return InkWell(
                onTap: () => _bukaDetail(menu),
                child: KartuMenuPetak(menu: menu),
              );
            },
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: jumlahKolom,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: hasil.length,
          itemBuilder: (context, indeks) {
            final menu = hasil[indeks];

            return InkWell(
              onTap: () => _bukaDetail(menu),
              child: KartuMenuPetak(
                menu: menu,
                isGrid: true,
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _kataKunci.dispose();
    super.dispose();
  }

  // Filter berdasarkan nama dan kategori
  List<Menu> _menuTersaring(List<Menu> daftar) {
    final kunci = _kataKunci.text.toLowerCase().trim();

    var hasil = daftar.where((menu) {
      return menu.nama.toLowerCase().contains(kunci) ||
          menu.kategori.toLowerCase().contains(kunci);
    }).toList();

    if (_kategoriTerpilih != 'semua') {
      hasil = hasil.where((menu) {
        return menu.kategori.toLowerCase() == _kategoriTerpilih;
      }).toList();
    }

    return hasil;
  }

  // Menerima pesanan dari FormPesanan
  void _tambahPesanan(String nama, int porsi) {
    setState(() {
      _daftarPesanan.add(
        Pesanan(nama: nama, porsi: porsi),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pesanan $nama sebanyak $porsi porsi berhasil ditambahkan.',
        ),
      ),
    );
  }

  // Mengganti tampilan daftar dan grid
  void _gantiTampilan() {
    setState(() {
      _gunakanGrid = !_gunakanGrid;
    });
  }

  // Membuka detail menu
  void _bukaDetail(Menu menu) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanRinciMenu(menu: menu),
      ),
    );
  }

  // Format waktu pembaruan cache Modul 7
  String _format(DateTime? waktu) {
    if (waktu == null) return '-';

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return 'pukul $jam.$menit';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProviderMenu>(
      builder: (context, provider, child) {
        final daftar = provider.daftar;

        final media = MediaQuery.of(context);
        final lebar = media.size.width.round();

        final arah = media.orientation == Orientation.portrait
            ? 'tegak'
            : 'mendatar';

        final menuTersedia =
            daftar.where((menu) => menu.tersedia).toList();

        final jumlahMenuTersedia = menuTersedia.length;

        final totalHarga = menuTersedia.fold<int>(
          0,
          (total, menu) => total + menu.harga,
        );

        final hasil = _menuTersaring(daftar);

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Ringkasan kantin
                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Kantin',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.restaurant_menu,
                              color: Colors.teal,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text('Jumlah menu tersedia'),
                            ),
                            Text('$jumlahMenuTersedia menu'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.payments,
                              color: Colors.teal,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text('Total harga menu tersedia'),
                            ),
                            Flexible(
                              child: Text(
                                formatRupiah(totalHarga),
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Informasi ukuran layar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Lebar: $lebar px'),
                      Text('Orientasi: $arah'),
                      IconButton(
                        tooltip: 'Ganti tampilan',
                        onPressed: _gantiTampilan,
                        icon: Icon(
                          _gunakanGrid
                              ? Icons.view_list
                              : Icons.grid_view,
                        ),
                      ),
                    ],
                  ),
                ),

                // Pencarian menu
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _kataKunci,
                    decoration: InputDecoration(
                      hintText: 'Cari menu',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _kataKunci.clear();
                          setState(() {});
                        },
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (teks) {
                      setState(() {});
                    },
                  ),
                ),

                // Filter kategori
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: _kategoriTerpilih == 'semua',
                        onSelected: (_) {
                          setState(() {
                            _kategoriTerpilih = 'semua';
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Makanan'),
                        selected: _kategoriTerpilih == 'makanan',
                        onSelected: (_) {
                          setState(() {
                            _kategoriTerpilih = 'makanan';
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Minuman'),
                        selected: _kategoriTerpilih == 'minuman',
                        onSelected: (_) {
                          setState(() {
                            _kategoriTerpilih = 'minuman';
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Bilah informasi cache Modul 7
                if (provider.dariCache)
                  Container(
                    width: double.infinity,
                    color: Colors.amber.shade100,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      'Menampilkan data tersimpan per ${_format(provider.diperbaruiPada)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),

                // Daftar menu dengan empat keadaan
                Expanded(
                  child: _isiMenu(provider, hasil),
                ),

                // Form pesanan
                FormPesanan(
                  onPesananDitambahkan: _tambahPesanan,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Widget untuk menampilkan keadaan galat dan tombol coba lagi.
class KartuGalat extends StatelessWidget {
  const KartuGalat({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
  });

  final String pesan;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(
              pesan,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget untuk menampilkan keadaan kosong tanpa tombol.
class PesanKosong extends StatelessWidget {
  const PesanKosong({
    super.key,
    required this.pesan,
  });

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inbox_outlined,
            size: 48,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Form pesanan
class FormPesanan extends StatefulWidget {
  final void Function(String nama, int porsi) onPesananDitambahkan;

  const FormPesanan({
    super.key,
    required this.onPesananDitambahkan,
  });

  @override
  State<FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<FormPesanan> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _porsiController = TextEditingController(text: '1');

  @override
  void dispose() {
    _namaController.dispose();
    _porsiController.dispose();
    super.dispose();
  }

  void _kirimPesanan() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nama = _namaController.text.trim();
    final porsi = int.parse(_porsiController.text.trim());

    widget.onPesananDitambahkan(nama, porsi);

    _namaController.clear();
    _porsiController.text = '1';

    _formKey.currentState!.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Form Pesanan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama pemesan',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                validator: (nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return 'Nama pemesan wajib diisi';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _porsiController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah porsi',
                  prefixIcon: Icon(Icons.restaurant),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                validator: (nilai) {
                  final porsi = int.tryParse(nilai ?? '');

                  if (porsi == null || porsi < 1) {
                    return 'Porsi harus berupa angka minimal 1';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _kirimPesanan,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Tambah Pesanan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu menu untuk ListView dan GridView
class KartuMenuPetak extends StatelessWidget {
  const KartuMenuPetak({
    super.key,
    required this.menu,
    this.isGrid = false,
  });

  final Menu menu;
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    final ikon = menu.kategori.toLowerCase() == 'minuman'
        ? Icons.local_cafe
        : Icons.restaurant;

    final warnaStatus = menu.tersedia ? Colors.teal : Colors.red;

    if (isGrid) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ikon,
                size: 32,
                color: Colors.teal,
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    menu.nama,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Text(
                menu.tersedia ? menu.kategori : 'Habis',
                style: TextStyle(
                  color: warnaStatus,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatRupiah(menu.harga),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 5,
      ),
      child: ListTile(
        leading: Icon(
          ikon,
          size: 30,
          color: Colors.teal,
        ),
        title: Text(
          menu.nama,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          menu.tersedia ? menu.kategori : 'Habis',
          style: TextStyle(color: warnaStatus),
        ),
        trailing: Text(
          formatRupiah(menu.harga),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
      ),
    );
  }
}
