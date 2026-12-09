import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _hp = TextEditingController();
  final _alamat = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_nama, _email, _pass, _hp, _alamat]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v, String label) => (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final session = context.read<Session>();
    final ok = await guard(context, () => session.register(nama: _nama.text, email: _email.text, password: _pass.text, noHp: _hp.text, alamat: _alamat.text));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      snack(context, 'Akun dibuat, silakan login');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Akun Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(children: [
            TextFormField(controller: _nama, decoration: const InputDecoration(labelText: 'Nama'), validator: (v) => _req(v, 'Nama')),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((v ?? '').trim()) ? null : 'Format email tidak valid',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password (min. 6 karakter)'),
              validator: (v) => (v ?? '').length < 6 ? 'Password minimal 6 karakter' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _hp, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'No. HP'), validator: (v) => _req(v, 'No. HP')),
            const SizedBox(height: 12),
            TextFormField(controller: _alamat, maxLines: 2, decoration: const InputDecoration(labelText: 'Alamat')),
            const SizedBox(height: 22),
            FilledButton(onPressed: _busy ? null : _submit, child: const Text('Daftar')),
          ]),
        ),
      ),
    );
  }
}
