import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../api.dart';
import '../../config.dart';
import '../../models.dart';
import '../../widgets/common.dart';

class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({super.key});
  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> with AutomaticKeepAliveClientMixin {
  List<Order>? _rows;
  String _filter = '';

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
      final q = _filter.isEmpty ? '' : '?status=${Uri.encodeQueryComponent(_filter)}';
      final r = await api.get('/admin/pesanan$q') as List;
      if (mounted) setState(() => _rows = r.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList());
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _rows = []);
        snack(context, e.message, error: true);
      }
    }
  }

  Future<void> _aksi(Future<dynamic> Function(ApiClient api) call, String pesan) async {
    final api = context.read<ApiClient>();
    final ok = await guard(context, () => call(api));
    if (!mounted) return;
    if (ok) snack(context, pesan);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final rows = _rows;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          Expanded(
            child: InputDecorator(
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _filter,
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Semua status')),
                    for (final s in kStatusPesanan) DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) {
                    _filter = v ?? '';
                    setState(() => _rows = null);
                    _load();
                  },
                ),
              ),
            ),
          ),
          IconButton(tooltip: 'Muat ulang', icon: const Icon(Icons.refresh), onPressed: _load),
        ]),
      ),
      Expanded(
        child: rows == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: rows.isEmpty
                    ? ListView(children: const [SizedBox(height: 140), Center(child: Text('Menunggu Pesanan Baru…'))])
                    : ListView(padding: const EdgeInsets.all(16), children: [for (final o in rows) _card(o)]),
              ),
      ),
    ]);
  }

  Widget _card(Order o) {
    final next = o.statusBerikut;
    final bisaLanjut = next != null && !(next == 'Diproses' && !o.sudahBayar);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Text('#${o.nomor} · ${o.namaPelanggan ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
            StatusChip(o.status),
          ]),
          Text('${tgl(o.tanggal)} · ${o.hpPelanggan ?? ''}\n${o.alamat}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 8),
          for (final i in o.items)
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text('${i.jumlah}× ${i.nama}${i.punyaLevel ? ' (Level ${i.level})' : ''}')),
              Text(rp(i.subtotal)),
            ]),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${o.metode} · ${o.statusBayar}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
            Text(rp(o.total), style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
          ]),
          if (!o.sudahBayar || bisaLanjut) const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (!o.sudahBayar)
              FilledButton.tonal(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: () => _aksi((api) => api.post('/admin/pesanan/${o.id}/verifikasi-pembayaran'), 'Pembayaran diverifikasi'),
                child: const Text('Verifikasi pembayaran'),
              ),
            if (bisaLanjut)
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: () => _aksi((api) => api.patch('/admin/pesanan/${o.id}/status', {'status': next}), 'Status diperbarui'),
                child: Text('→ $next'),
              ),
          ]),
        ]),
      ),
    );
  }
}
