import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../api.dart';
import '../../models.dart';
import '../../widgets/common.dart';
import 'product_form.dart';

class AdminMenuTab extends StatefulWidget {
  const AdminMenuTab({super.key});
  @override
  State<AdminMenuTab> createState() => _AdminMenuTabState();
}

class _AdminMenuTabState extends State<AdminMenuTab> with AutomaticKeepAliveClientMixin {
  List<Produk>? _rows;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final r = await api.get('/produk') as List;
      if (mounted) setState(() => _rows = r.map((e) => Produk.fromJson(e as Map<String, dynamic>)).toList());
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _rows = []);
        snack(context, e.message, error: true);
      }
    }
  }

  Future<void> _form([Produk? p]) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => ProductFormScreen(produk: p)));
    if (saved == true) _load();
  }

  Future<void> _hapus(Produk p) async {
    final api = context.read<ApiClient>();
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('Menu "${p.nama}" akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    final ok = await guard(context, () => api.delete('/produk/${p.id}'));
    if (!mounted) return;
    if (ok) snack(context, 'Menu dihapus');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final rows = _rows;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _form(), icon: const Icon(Icons.add), label: const Text('Tambah menu')),
      body: rows == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 90), children: [
                for (final p in rows)
                  Card(
                    child: ListTile(
                      leading: ProductImage(p.emoji, size: 48, radius: 10),
                      title: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${rp(p.harga)} · ${p.tersedia ? 'Stok ${p.stok}' : 'Stok Habis'} · ${p.kategori}${p.favorit ? ' · ★' : ''}'),
                      onTap: () => _form(p),
                      trailing: IconButton(tooltip: 'Hapus', icon: const Icon(Icons.delete_outline), onPressed: () => _hapus(p)),
                    ),
                  ),
              ]),
            ),
    );
  }
}
