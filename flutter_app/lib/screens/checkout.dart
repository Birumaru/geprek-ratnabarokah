import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../providers/cart.dart';
import '../providers/session.dart';
import '../widgets/common.dart';
import 'order_detail.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _alamat;
  String _metode = kMetodePembayaran.first;
  bool _sudahBayar = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _alamat = TextEditingController(text: context.read<Session>().user?.alamat ?? '');
  }

  @override
  void dispose() {
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _buat() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final api = context.read<ApiClient>();
    final cart = context.read<CartProvider>();
    Order? order;
    final ok = await guard(context, () async {
      final j = await api.post('/pesanan', {
        'alamat_pengiriman': _alamat.text.trim(),
        'metode_pembayaran': _metode,
        'bayar_sekarang': _metode != 'Cash' && _sudahBayar,
      }) as Map<String, dynamic>;
      order = Order.fromJson(j);
      cart.clearLocal();
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && order != null) {
      final nav = Navigator.of(context);
      nav.popUntil((r) => r.isFirst);
      nav.push(MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order!.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CartProvider>().cart;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
            controller: _alamat,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Alamat Pengiriman', prefixIcon: Icon(Icons.location_on_outlined)),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Alamat wajib diisi' : null,
          ),
          const SizedBox(height: 18),
          const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          for (final m in kMetodePembayaran) ChoiceTile(label: m, selected: _metode == m, onTap: () => setState(() => _metode = m)),
          if (_metode != 'Cash')
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _sudahBayar,
              onChanged: (v) => setState(() => _sudahBayar = v ?? false),
              title: const Text('Saya sudah membayar (konfirmasi pembayaran)'),
            ),
          const SizedBox(height: 8),
          SummaryCard(subtotal: c.subtotal, ongkir: c.ongkir, total: c.total, totalLabel: 'Total Pembayaran'),
          const Text(
            'Cash dibayar saat pesanan diterima dan diverifikasi restoran. Untuk Transfer/E-wallet, centang konfirmasi jika sudah membayar, atau konfirmasi nanti di halaman pesanan.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(padding: const EdgeInsets.all(16), child: FilledButton(onPressed: _busy ? null : _buat, child: const Text('BUAT PESANAN'))),
      ),
    );
  }
}
