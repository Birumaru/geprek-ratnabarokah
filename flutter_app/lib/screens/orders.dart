import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../models.dart';
import '../widgets/common.dart';
import 'order_detail.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<Order>? _rows;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final r = await api.get('/pesanan') as List;
      if (mounted) setState(() => _rows = r.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList());
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _rows = []);
        snack(context, e.message, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: rows == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: rows.isEmpty
                  ? ListView(children: const [SizedBox(height: 160), Center(child: Text('Belum ada pesanan'))])
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      for (final o in rows)
                        Card(
                          child: ListTile(
                            onTap: () async {
                              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)));
                              if (mounted) _load();
                            },
                            title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('#${o.nomor}', style: const TextStyle(fontWeight: FontWeight.w800)), StatusChip(o.status)]),
                            subtitle: Text('${tgl(o.tanggal)} · ${o.items.length} menu\n${rp(o.total)}'),
                            isThreeLine: true,
                          ),
                        ),
                    ]),
            ),
    );
  }
}
