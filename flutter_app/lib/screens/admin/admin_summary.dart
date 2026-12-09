import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../api.dart';
import '../../config.dart';
import '../../models.dart';
import '../../widgets/common.dart';

class AdminSummaryTab extends StatefulWidget {
  const AdminSummaryTab({super.key});
  @override
  State<AdminSummaryTab> createState() => _AdminSummaryTabState();
}

class _AdminSummaryTabState extends State<AdminSummaryTab> {
  Ringkasan? _r;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final j = await api.get('/admin/ringkasan') as Map<String, dynamic>;
      if (mounted) setState(() => _r = Ringkasan.fromJson(j));
    } on ApiException catch (e) {
      if (mounted) snack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    if (r == null) return const Center(child: CircularProgressIndicator());
    final red = Theme.of(context).colorScheme.primary;
    Widget stat(String label, String value) => Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: red)),
              Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
            ]),
          ),
        );
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            for (final s in kStatusPesanan) stat(s, '${r.perStatus[s] ?? 0}'),
            stat('Pendapatan (selesai)', rp(r.pendapatan)),
            stat('Menu', '${r.totalProduk}'),
            stat('Pelanggan', '${r.totalPelanggan}'),
          ],
        ),
      ]),
    );
  }
}
