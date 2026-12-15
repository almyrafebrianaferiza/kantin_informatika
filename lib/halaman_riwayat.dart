import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'item_antrean.dart';
import 'keranjang_state.dart';
import 'main.dart' show formatRupiah;
import 'menu.dart';
import 'pesanan.dart' as model_pesanan;
import 'provider_menu.dart';
import 'provider_pesanan.dart';

class HalamanRiwayat extends StatelessWidget {
  const HalamanRiwayat({super.key, this.onBukaKeranjang});

  final VoidCallback? onBukaKeranjang;

  Future<void> _sinkronkan(BuildContext context) async {
    final provider = context.read<ProviderPesanan>();
    final ringkasan = await provider.sinkronkan();
    if (!context.mounted) return;

    final pesan =
        ringkasan.terkirim == 0 &&
            ringkasan.gagal == 0 &&
            ringkasan.ditunda == 0
        ? 'Tidak ada antrean untuk dikirim.'
        : 'Sinkronisasi: ${ringkasan.terkirim} terkirim, '
              '${ringkasan.gagal} gagal, ${ringkasan.ditunda} ditunda.';

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _pesanUlang(BuildContext context, ItemAntrean item) async {
    final daftarMenu = context.read<ProviderMenu>().daftar;
    final keranjang = context.read<KeranjangState>();
    final menuById = <int, Menu>{for (final m in daftarMenu) m.id: m};

    final dilewati = <String>[];
    var berhasil = 0;

    for (final bagian in item.draft.item) {
      final menu = menuById[bagian.menuId];
      if (menu == null) {
        dilewati.add('Menu #${bagian.menuId}');
        continue;
      }
      final galat = keranjang.tambah(menu, jumlah: bagian.porsi);
      if (galat != null) {
        dilewati.add('${menu.nama} ($galat)');
      } else {
        berhasil++;
      }
    }

    await context.read<ProviderPesanan>().hapusAntrean(item.id);
    if (!context.mounted) return;

    final pesan = dilewati.isEmpty
        ? '$berhasil item dimasukkan kembali ke keranjang.'
        : '$berhasil item masuk keranjang. Dilewati: ${dilewati.join(', ')}';

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));

    if (berhasil > 0) {
      onBukaKeranjang?.call();
    }
  }

  String _formatWaktu(DateTime waktu) {
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    return '$jam.$menit';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProviderPesanan>();
    final antrean = provider.antrean;
    final riwayat = provider.riwayat;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat & Antrean'),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan antrean',
            onPressed: provider.sedangSinkron
                ? null
                : () => _sinkronkan(context),
            icon: provider.sedangSinkron
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<ProviderPesanan>().muat(),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (antrean.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Text(
                  'Antrean Pengiriman',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              for (final item in antrean)
                _KartuAntrean(
                  item: item,
                  waktuText: _formatWaktu(item.dibuatPada),
                  onPesanUlang: () => _pesanUlang(context, item),
                  onHapus: () =>
                      context.read<ProviderPesanan>().hapusAntrean(item.id),
                ),
              const SizedBox(height: 12),
            ],
            if (provider.pesanGalatRiwayat != null)
              Card(
                color: Colors.amber.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Riwayat server belum termuat: ${provider.pesanGalatRiwayat}',
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.read<ProviderPesanan>().muat(),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                'Riwayat Pesanan Server',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            if (provider.sedangMemuat && riwayat.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (riwayat.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Belum ada riwayat pesanan')),
              )
            else
              for (final pesanan in riwayat) _KartuRiwayat(pesanan: pesanan),
          ],
        ),
      ),
    );
  }
}

class _KartuAntrean extends StatelessWidget {
  const _KartuAntrean({
    required this.item,
    required this.waktuText,
    required this.onPesanUlang,
    required this.onHapus,
  });

  final ItemAntrean item;
  final String waktuText;
  final VoidCallback onPesanUlang;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final gagal = item.status == 'gagal';

    return Card(
      color: gagal ? Colors.red.shade50 : Colors.amber.shade50,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  gagal ? Icons.error_outline : Icons.schedule,
                  color: gagal ? Colors.red : Colors.orange.shade800,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.ringkasan,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: Text(
                    gagal ? 'Gagal' : 'Menunggu terkirim',
                    style: TextStyle(
                      fontSize: 12,
                      color: gagal
                          ? Colors.red.shade900
                          : Colors.orange.shade900,
                    ),
                  ),
                  backgroundColor: gagal
                      ? Colors.red.shade100
                      : Colors.amber.shade200,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Dibuat pukul $waktuText'
              '${item.percobaan > 0 ? ' • Percobaan: ${item.percobaan}x' : ''}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (item.draft.catatan != null &&
                item.draft.catatan!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Catatan: ${item.draft.catatan}'),
              ),
            if (gagal) ...[
              const SizedBox(height: 6),
              Text(
                'Sebab: ${item.pesanGalat ?? 'Pesanan ditolak server'}',
                style: TextStyle(
                  color: Colors.red.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: onHapus, child: const Text('Hapus')),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: onPesanUlang,
                    icon: const Icon(Icons.replay, size: 18),
                    label: const Text('Pesan ulang'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KartuRiwayat extends StatelessWidget {
  const _KartuRiwayat({required this.pesanan});

  final model_pesanan.Pesanan pesanan;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.receipt_long, color: Colors.teal),
        title: Text('#${pesanan.id} • ${pesanan.namaPembeli}'),
        subtitle: pesanan.catatan != null && pesanan.catatan!.trim().isNotEmpty
            ? Text('Catatan: ${pesanan.catatan}')
            : const Text('Pesanan diterima'),
        trailing: Text(
          formatRupiah(pesanan.total),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
      ),
    );
  }
}
