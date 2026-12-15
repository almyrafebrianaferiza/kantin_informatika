import 'package:flutter/material.dart';

import 'menu.dart';

class FormPesanan extends StatefulWidget {
  const FormPesanan({super.key, required this.menu});

  final Menu menu;

  @override
  State<FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<FormPesanan> {
  final _kunciForm = GlobalKey<FormState>();

  int _jumlahPorsi = 1;
  bool _sudahDiisi = false;

  // Dialog penanya untuk konfirmasi keluar
  Future<bool> _tanyaKeluar() async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar tanpa menyimpan?'),
          content: const Text('Isian pesanan Anda akan hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    return jawaban ?? false;
  }

  // Menyimpan pesanan
  void _simpan() {
    if (_kunciForm.currentState!.validate()) {
      _kunciForm.currentState!.save();

      Navigator.of(context).pop(_jumlahPorsi);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_sudahDiisi,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final navigator = Navigator.of(context);
        final keluar = await _tanyaKeluar();

        if (keluar && mounted) {
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Pesan ${widget.menu.nama}')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _kunciForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Menu: ${widget.menu.nama}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                // Input nama pemesan
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Nama pemesan',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() {
                        _sudahDiisi = true;
                      });
                    }
                  },
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Nama wajib diisi';
                    }

                    if (nilai.trim().length < 3) {
                      return 'Nama minimal 3 huruf';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // Input jumlah porsi
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Jumlah porsi',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  initialValue: '1',
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() {
                        _sudahDiisi = true;
                      });
                    }
                  },
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Jumlah porsi wajib diisi';
                    }

                    final angka = int.tryParse(nilai.trim());

                    if (angka == null) {
                      return 'Isi dengan angka saja';
                    }

                    if (angka < 1 || angka > 10) {
                      return 'Pesanan 1 sampai 10 porsi';
                    }

                    return null;
                  },
                  onSaved: (nilai) {
                    _jumlahPorsi = int.parse(nilai!.trim());
                  },
                ),

                const SizedBox(height: 20),

                // Tombol pesan
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _simpan,
                    child: const Text('Pesan'),
                  ),
                ),

                const SizedBox(height: 12),

                // Indikator form mulai diisi
                if (_sudahDiisi)
                  const Text(
                    'Form mulai diisi',
                    style: TextStyle(color: Colors.green),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
