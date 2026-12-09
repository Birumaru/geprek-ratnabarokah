import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart.dart';
import '../config.dart';
import '../widgets/common.dart';
import 'checkout.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await guard(context, () => context.read<CartProvider>().load());
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CartProvider>();
    final c = cp.cart;
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : c.items.isEmpty
              ? const Center(child: Text('Keranjang masih kosong 🛒'))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  for (final i in c.items)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(children: [
                          ProductImage(i.emoji, size: 60, radius: 12),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(i.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                              if (i.punyaLevel) Text('Level ${i.level} · ${kLevelSambal[i.level]}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                              Text(rp(i.harga), style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
                            ]),
                          ),
                          Row(children: [
                            IconButton(
                              tooltip: i.jumlah == 1 ? 'Hapus' : 'Kurangi',
                              icon: Icon(i.jumlah == 1 ? Icons.delete_outline : Icons.remove_circle_outline),
                              onPressed: () => guard(context, () => cp.setJumlah(i, i.jumlah - 1)),
                            ),
                            Text('${i.jumlah}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            IconButton(
                              tooltip: 'Tambah',
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: i.jumlah >= i.stok ? null : () => guard(context, () => cp.setJumlah(i, i.jumlah + 1)),
                            ),
                          ]),
                        ]),
                      ),
                    ),
                  SummaryCard(subtotal: c.subtotal, ongkir: c.ongkir, total: c.total),
                ]),
      bottomNavigationBar: c.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen())), child: const Text('Checkout')),
              ),
            ),
    );
  }
}
