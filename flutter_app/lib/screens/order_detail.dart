import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../models.dart';
import '../widgets/common.dart';

/// Detail pesanan + lini masa status (UC-08). Dipakai pelanggan.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final int orderId;
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _o;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final j = await context.read<ApiClient>().get('/pesanan/${widget.orderId}') as Map<String, dynamic>;
      if (mounted) setState(() => _o = Order.fromJson(j));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _konfirmasi() async {
    final api = context.read<ApiClient>();
    final ok = await guard(context, () async {
      final j = await api.post('/pesanan/${widget.orderId}/konfirmasi-pembayaran') as Map<String, dynamic>;
      _o = Order.fromJson(j);
    });
    if (ok && mounted) {
      setState(() {});
      snack(context, 'Pembayaran dikonfirmasi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _o;
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: o == null
          ? Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('Pesanan #${o.nomor}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        StatusChip(o.status),
                      ]),
                      Text(tgl(o.tanggal), style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      const SizedBox(height: 12),
                      OrderTimeline(steps: o.timeline),
                      const Divider(),
                      for (final i in o.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Expanded(child: Text('${i.jumlah}× ${i.nama}${i.punyaLevel ? ' (Level ${i.level})' : ''}')),
                            Text(rp(i.subtotal)),
                          ]),
                        ),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Ongkir'), Text(rp(o.ongkir))]),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.w800)),
                        Text(rp(o.total), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Theme.of(context).colorScheme.primary)),
                      ]),
                      const SizedBox(height: 10),
                      Text('Bayar: ${o.metode} · ${o.statusBayar}\nAlamat: ${o.alamat}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ]),
                  ),
                ),
                if (!o.sudahBayar && o.metode != 'Cash')
                  Padding(padding: const EdgeInsets.only(top: 12), child: FilledButton(onPressed: _konfirmasi, child: const Text('Konfirmasi Pembayaran'))),
                Padding(padding: const EdgeInsets.only(top: 12), child: OutlinedButton(onPressed: _load, child: const Text('Segarkan Status'))),
              ]),
            ),
    );
  }
}

class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.steps});
  final List<TimelineStep> steps;
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 28,
              child: Column(children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor: steps[i].done ? Colors.green.shade600 : Colors.grey.shade300,
                  child: steps[i].done ? const Icon(Icons.check, size: 13, color: Colors.white) : null,
                ),
                if (i < steps.length - 1) Expanded(child: Container(width: 2, color: Colors.grey.shade300)),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16, left: 6),
                child: Text(steps[i].label, style: TextStyle(fontWeight: steps[i].done ? FontWeight.w700 : null, color: steps[i].done ? null : Colors.black45)),
              ),
            ),
          ]),
        ),
    ]);
  }
}
