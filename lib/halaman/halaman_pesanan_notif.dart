import 'package:flutter/material.dart';

class HalamanPesananNotif extends StatelessWidget {
  const HalamanPesananNotif({super.key});

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.notifications_active, size: 56, color: Colors.teal),
              const SizedBox(height: 16),
              Text(
                id != null ? 'Pesanan #$id' : 'Pesanan',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Dibuka dari notifikasi pesanan.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
