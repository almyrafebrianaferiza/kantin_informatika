import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'draft_pesanan.dart';
import 'galat_api.dart';
import 'keranjang_state.dart';
import 'main.dart' show formatRupiah;
import 'provider_pesanan.dart';

class HalamanKeranjang extends StatefulWidget {
  const HalamanKeranjang({super.key});

  @override
  State<HalamanKeranjang> createState() => _HalamanKeranjangState();
}

class _HalamanKeranjangState extends State<HalamanKeranjang> {
  final _namaController = TextEditingController();
  final _catatanController = TextEditingController();
  String? _galatNama;
  String? _pesanGalatUmum;

  @override
  void dispose() {
    _namaController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _kirimPesanan(KeranjangState keranjang) async {
    if (keranjang.items.isEmpty) return;

    setState(() {
      _galatNama = null;
      _pesanGalatUmum = null;
    });

    final catatan = _catatanController.text.trim();
    final draft = DraftPesanan(
      namaPembeli: _namaController.text.trim(),
      catatan: catatan.isEmpty ? null : catatan,
      item: keranjang.items
          .map((e) => ItemDraft(menuId: e.menu.id, porsi: e.jumlah))
          .toList(),
    );

    try {
      final hasil = await context.read<ProviderPesanan>().buatPesanan(draft);
      if (!mounted) return;

      keranjang.kosongkan();
      _namaController.clear();
      _catatanController.clear();

      if (hasil.diantrekan) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tidak ada sambungan. Pesanan masuk antrean (Menunggu terkirim).',
            ),
          ),
        );
      } else {
        final pesanan = hasil.pesanan!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Pesanan #${pesanan.id} diterima! Total: ${formatRupiah(pesanan.total)}',
            ),
          ),
        );
      }
    } on GagalValidasi catch (e) {
      if (!mounted) return;
      final galatKolom = e.kolom['nama_pembeli'] ?? e.kolom['nama'];
      final rincian = e.kolom.values.expand((v) => v).join(' ');
      setState(() {
        _galatNama = galatKolom?.join(', ');
        _pesanGalatUmum = rincian.isNotEmpty ? rincian : e.pesan;
      });
    } on GagalKonflik catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanGalatUmum = e.pesan;
      });
    } on GagalServer catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanGalatUmum = 'Galat server (${e.kode}): ${e.pesan}';
      });
    } on GagalApi catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanGalatUmum = e.pesan;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final keranjang = context.watch<KeranjangState>();
    final items = keranjang.items;
    final sedangMengirim = context.watch<ProviderPesanan>().sedangMengirim;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan keranjang',
            onPressed: items.isEmpty
                ? null
                : () => context.read<KeranjangState>().kosongkan(),
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  Column(
                    key: ValueKey(items[i].menu.id),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].menu.nama,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${items[i].jumlah} porsi × '
                        '${formatRupiah(items[i].menu.harga)}',
                      ),
                      Text('Subtotal: ${formatRupiah(items[i].subtotal)}'),
                      Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            tooltip: 'Kurangi ${items[i].menu.nama}',
                            onPressed: () => context
                                .read<KeranjangState>()
                                .kurangi(items[i].menu.id),
                            icon: const Icon(Icons.remove),
                          ),
                          IconButton(
                            tooltip: 'Tambah ${items[i].menu.nama}',
                            onPressed: () {
                              final galat = context
                                  .read<KeranjangState>()
                                  .tambah(items[i].menu);

                              if (galat != null) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(galat)));
                              }
                            },
                            icon: const Icon(Icons.add),
                          ),
                          TextButton(
                            onPressed: () => context
                                .read<KeranjangState>()
                                .hapus(items[i].menu.id),
                            child: const Text('Hapus menu'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (i < items.length - 1) const Divider(),
                ],
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kirim Pesanan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_pesanGalatUmum != null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              _pesanGalatUmum!,
                              style: TextStyle(color: Colors.red.shade900),
                            ),
                          ),
                        TextField(
                          controller: _namaController,
                          decoration: InputDecoration(
                            labelText: 'Nama pembeli',
                            errorText: _galatNama,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _catatanController,
                          decoration: const InputDecoration(
                            labelText: 'Catatan pesanan (opsional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: sedangMengirim
                                ? null
                                : () => _kirimPesanan(keranjang),
                            icon: sedangMengirim
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send),
                            label: Text(
                              sedangMengirim
                                  ? 'Mengirim...'
                                  : 'Kirim Pesanan',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${keranjang.jumlahJenis} jenis • '
            '${keranjang.totalPorsi} porsi\n'
            'Total: ${formatRupiah(keranjang.totalHarga)}',
          ),
        ),
      ),
    );
  }
}
