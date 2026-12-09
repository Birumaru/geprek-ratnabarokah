import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../models.dart';
import '../providers/cart.dart';
import '../providers/session.dart';
import '../widgets/common.dart';
import 'cart.dart';
import 'orders.dart';
import 'product_detail.dart';
import 'profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Produk> _produk = [];
  String _q = '';
  bool _all = false;
  bool _loading = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
    context.read<CartProvider>().load().catchError((_) {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final q = _q.isEmpty ? '' : '?q=${Uri.encodeQueryComponent(_q)}';
      final rows = await api.get('/produk$q') as List;
      if (!mounted) return;
      setState(() {
        _produk = rows.map((e) => Produk.fromJson(e as Map<String, dynamic>)).toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      snack(context, e.message, error: true);
    }
  }

  Future<void> _open(Produk p) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(produkId: p.id)));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<Session>().user!;
    final cart = context.watch<CartProvider>().cart;
    final favorit = _produk.where((p) => p.favorit).toList();
    final tampil = (_q.isNotEmpty || _all) ? _produk : favorit;

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          CircleAvatar(radius: 16, backgroundColor: const Color(0xFFF5B335), child: Text(user.nama.isEmpty ? '?' : user.nama[0].toUpperCase(), style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold))),
          const SizedBox(width: 10),
          Flexible(child: Text(user.nama, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            icon: Badge(isLabelVisible: cart.count > 0, label: Text('${cart.count}'), child: const Icon(Icons.shopping_cart_outlined)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'pesanan') Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersScreen()));
              if (v == 'profil') Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
              if (v == 'logout') context.read<Session>().logout();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pesanan', child: Text('Pesanan Saya')),
              PopupMenuItem(value: 'profil', child: Text('Profil')),
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextField(
            decoration: const InputDecoration(hintText: 'Search menu', prefixIcon: Icon(Icons.search)),
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), () {
                _q = v.trim();
                _load();
              });
            },
          ),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(_q.isNotEmpty ? 'HASIL PENCARIAN' : (_all ? 'DAFTAR MENU' : 'MENU FAVORIT'), style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
            if (_q.isEmpty) TextButton(onPressed: () => setState(() => _all = !_all), child: Text(_all ? 'Favorit' : 'Lainnya ›')),
          ]),
          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (tampil.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Menu tidak ditemukan')))
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: .86,
              children: tampil.map((p) => _ProdukCard(p, onTap: () => _open(p))).toList(),
            ),
        ]),
      ),
    );
  }
}

class _ProdukCard extends StatelessWidget {
  const _ProdukCard(this.p, {required this.onTap});
  final Produk p;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(children: [
            Expanded(child: ProductTile(p.emoji)),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(children: [
                Text(p.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(p.tersedia ? rp(p.harga) : 'Stok Habis', style: TextStyle(color: p.tersedia ? Colors.black54 : Colors.red.shade800, fontWeight: p.tersedia ? null : FontWeight.w700)),
              ]),
            ),
          ]),
        ),
      );
}
