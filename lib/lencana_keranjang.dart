import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'keranjang_state.dart';

class LencanaKeranjang extends StatelessWidget {
  const LencanaKeranjang({super.key});

  @override
  Widget build(BuildContext context) {
    final total = context.select<KeranjangState, int>(
      (state) => state.totalPorsi,
    );

    return Badge.count(
      count: total,
      isLabelVisible: total > 0,
      child: const Icon(Icons.shopping_cart),
    );
  }
}
