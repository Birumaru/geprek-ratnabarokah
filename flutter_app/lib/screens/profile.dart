import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nama, _hp, _alamat;
  final _form = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final u = context.read<Session>().user!;
    _nama = TextEditingController(text: u.nama);
    _hp = TextEditingController(text: u.noHp);
    _alamat = TextEditingController(text: u.alamat);
  }

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final s = context.read<Session>();
    final ok = await guard(context, () => s.updateProfile(nama: _nama.text, noHp: _hp.text, alamat: _alamat.text));
    if (ok && mounted) snack(context, 'Profil disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<Session>().user!;
    String? req(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(initialValue: u.email, enabled: false, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 12),
          TextFormField(controller: _nama, decoration: const InputDecoration(labelText: 'Nama'), validator: req),
          const SizedBox(height: 12),
          TextFormField(controller: _hp, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'No. HP'), validator: req),
          const SizedBox(height: 12),
          TextFormField(controller: _alamat, maxLines: 3, decoration: const InputDecoration(labelText: 'Alamat')),
          const SizedBox(height: 20),
          FilledButton(onPressed: _simpan, child: const Text('Simpan')),
        ]),
      ),
    );
  }
}
