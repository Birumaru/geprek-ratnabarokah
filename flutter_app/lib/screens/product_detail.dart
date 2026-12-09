import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../providers/cart.dart';
import '../widgets/common.dart';
import 'cart.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.produkId});
  final int produkId;
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Produk? _p;
  String? _error;
  int _level = 1;
  int _qty = 1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final j = await context.read<ApiClient>().get('/produk/${widget.produkId}') as Map<String, dynamic>;
      if (mounted) setState(() => _p = Produk.fromJson(j));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _tambah() async {
    final p = _p!;
    setState(() => _busy = true);
    final cart = context.read<CartProvider>();
    final ok = await guard(context, () => cart.add(p.id, _qty, p.punyaLevel ? _level : 1));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    final lagi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ditambahkan ke keranjang'),
        content: const Text('Tambah menu lain?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tidak')),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(80, 40)), onPressed: () => Navigator.pop(ctx, true), child: const Text('Ya')),
        ],
      ),
    );
    if (!mounted) return;
    if (lagi == true) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const CartScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: p == null
          ? Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!))
          : ListView(padding: const EdgeInsets.all(16), children: [
              ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(height: 200, child: ProductTile(p.emoji))),
              const SizedBox(height: 14),
              Text(p.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text(rp(p.harga), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 6),
              Text(p.deskripsi, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: StatusChip(p.tersedia ? 'Stok ${p.stok}' : 'Stok Habis')),
              if (p.punyaLevel) ...[
                const SizedBox(height: 16),
                const Text('Level', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final l in kLevelSambal.keys) ChoiceChip(label: Text('Level $l'), selected: _level == l, onSelected: (_) => setState(() => _level = l)),
                ]),
                const SizedBox(height: 6),
                Text(kLevelSambal[_level]!, style: const TextStyle(color: Colors.black54)),
              ],
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Jumlah', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Row(children: [
                  IconButton.outlined(onPressed: _qty > 1 ? () => setState(() => _qty--) : null, icon: const Icon(Icons.remove)),
                  SizedBox(width: 40, child: Text('$_qty', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                  IconButton.outlined(onPressed: _qty < p.stok ? () => setState(() => _qty++) : null, icon: const Icon(Icons.add)),
                ]),
              ]),
            ]),
      bottomNavigationBar: p == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(onPressed: (p.tersedia && !_busy) ? _tambah : null, child: Text(p.tersedia ? 'TAMBAH KE KERANJANG' : 'STOK HABIS')),
              ),
            ),
    );
  }
}
