import 'package:flutter/material.dart';
import '../api.dart';

/// 45000 -> "Rp45.000"
String rp(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp$b';
}

String tgl(DateTime d) {
  String p(int x) => x.toString().padLeft(2, '0');
  const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${bulan[d.month - 1]} ${d.year}, ${p(d.hour)}.${p(d.minute)}';
}

void snack(BuildContext context, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg), backgroundColor: error ? Colors.red.shade800 : null));
}

/// Jalankan aksi async; tampilkan pesan error dari server bila gagal. Mengembalikan true jika sukses.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } on ApiException catch (e) {
    if (context.mounted) snack(context, e.message, error: true);
  } catch (e) {
    if (context.mounted) snack(context, 'Terjadi kesalahan: $e', error: true);
  }
  return false;
}

/// Gambar produk berbasis emoji (tanpa aset gambar).
class ProductImage extends StatelessWidget {
  const ProductImage(this.emoji, {super.key, this.size = 96, this.radius = 16});
  final String emoji;
  final double size, radius;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(colors: [Color(0xFFFFE3B8), Color(0xFFFFC58A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Text(emoji, style: TextStyle(fontSize: size * .5)),
      );
}

/// Gambar emoji yang mengisi seluruh ruang induknya (untuk kartu grid).
class ProductTile extends StatelessWidget {
  const ProductTile(this.emoji, {super.key});
  final String emoji;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) => Container(
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFFE3B8), Color(0xFFFFC58A)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Text(emoji, style: TextStyle(fontSize: (c.maxHeight * .55).clamp(24.0, 64.0))),
        ),
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'Selesai' || 'Berhasil' => (Colors.green.shade100, Colors.green.shade900),
      'Menunggu Pembayaran' || 'Belum Dibayar' => (Colors.amber.shade100, Colors.brown.shade800),
      _ => (Colors.red.shade50, Colors.red.shade900),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(status, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.subtotal, required this.ongkir, required this.total, this.totalLabel = 'Total'});
  final double subtotal, ongkir, total;
  final String totalLabel;
  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : null, fontSize: bold ? 18 : null)),
            Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w800 : null, fontSize: bold ? 18 : null)),
          ]),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          row('Subtotal', rp(subtotal)),
          row('Ongkir', rp(ongkir)),
          const Divider(),
          row(totalLabel, rp(total), bold: true),
        ]),
      ),
    );
  }
}

/// Pilihan bergaya radio tanpa API RadioListTile (stabil lintas versi Flutter).
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({super.key, required this.label, required this.selected, required this.onTap, this.subtitle});
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.primary;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: selected ? c : Colors.transparent, width: 1.5)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? c : null),
        title: Text(label),
        subtitle: subtitle == null ? null : Text(subtitle!),
      ),
    );
  }
}
