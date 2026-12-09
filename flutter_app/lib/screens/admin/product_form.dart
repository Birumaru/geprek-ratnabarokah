import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../api.dart';
import '../../models.dart';
import '../../widgets/common.dart';

/// Tambah / ubah menu, harga, dan stok (FR-19, FR-20).
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.produk});
  final Produk? produk;
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama, _desk, _harga, _stok, _emoji;
  late String _kategori;
  late bool _favorit, _level;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _nama = TextEditingController(text: p?.nama ?? '');
    _desk = TextEditingController(text: p?.deskripsi ?? '');
    _harga = TextEditingController(text: p == null ? '' : p.harga.round().toString());
    _stok = TextEditingController(text: (p?.stok ?? 0).toString());
    _emoji = TextEditingController(text: p?.emoji ?? '🍗');
    _kategori = p?.kategori ?? 'Makanan';
    _favorit = p?.favorit ?? false;
    _level = p?.punyaLevel ?? false;
  }

  @override
  void dispose() {
    for (final c in [_nama, _desk, _harga, _stok, _emoji]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final api = context.read<ApiClient>();
    final body = {
      'nama_produk': _nama.text.trim(),
      'deskripsi': _desk.text.trim(),
      'harga': double.parse(_harga.text.trim()),
      'stok': int.parse(_stok.text.trim()),
      'kategori': _kategori,
      'emoji': _emoji.text.trim().isEmpty ? '🍗' : _emoji.text.trim(),
      'favorit': _favorit,
      'punya_level': _level,
    };
    final ok = await guard(context, () async {
      if (widget.produk == null) {
        await api.post('/produk', body);
      } else {
        await api.put('/produk/${widget.produk!.id}', body);
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      snack(context, 'Menu disimpan');
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.produk == null ? 'Tambah Menu' : 'Ubah Menu')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(controller: _nama, decoration: const InputDecoration(labelText: 'Nama menu'), validator: (v) => (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null),
          const SizedBox(height: 12),
          TextFormField(controller: _desk, maxLines: 2, decoration: const InputDecoration(labelText: 'Deskripsi')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  return (n == null || n < 0) ? 'Harga tidak valid' : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _stok,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok'),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return (n == null || n < 0) ? 'Stok tidak valid' : null;
                },
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextFormField(controller: _emoji, decoration: const InputDecoration(labelText: 'Emoji gambar')),
          const SizedBox(height: 14),
          SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'Makanan', label: Text('Makanan')), ButtonSegment(value: 'Minuman', label: Text('Minuman'))],
            selected: {_kategori},
            onSelectionChanged: (s) => setState(() => _kategori = s.first),
          ),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Menu favorit (tampil di Home)'), value: _favorit, onChanged: (v) => setState(() => _favorit = v)),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Bisa pilih level sambal (1–4)'), value: _level, onChanged: (v) => setState(() => _level = v)),
          const SizedBox(height: 12),
          FilledButton(onPressed: _busy ? null : _simpan, child: const Text('Simpan')),
        ]),
      ),
    );
  }
}
