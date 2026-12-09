import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import '../models.dart';

/// Status login (token + data user) yang disimpan di perangkat.
class Session extends ChangeNotifier {
  Session(this.api) {
    api.onUnauthorized = () => logout();
  }
  final ApiClient api;
  AppUser? user;
  bool ready = false;

  Future<void> init() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final t = sp.getString('token');
      final u = sp.getString('user');
      if (t != null && u != null) {
        api.token = t;
        user = AppUser.fromJson(jsonDecode(u) as Map<String, dynamic>);
      }
    } catch (_) {/* abaikan: mulai dari kondisi logout */}
    ready = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final r = await api.post('/auth/login', {'email': email.trim(), 'password': password}) as Map<String, dynamic>;
    api.token = r['token'] as String;
    user = AppUser.fromJson(r['user'] as Map<String, dynamic>);
    await _persist();
    notifyListeners();
  }

  Future<void> register({required String nama, required String email, required String password, required String noHp, required String alamat}) async {
    await api.post('/auth/register', {'nama': nama.trim(), 'email': email.trim(), 'password': password, 'no_hp': noHp.trim(), 'alamat': alamat.trim()});
  }

  Future<void> updateProfile({required String nama, required String noHp, required String alamat}) async {
    final r = await api.put('/profil', {'nama': nama.trim(), 'no_hp': noHp.trim(), 'alamat': alamat.trim()}) as Map<String, dynamic>;
    user = AppUser.fromJson(r);
    await _persist();
    notifyListeners();
  }

  Future<void> logout() async {
    api.token = null;
    user = null;
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.remove('token');
      await sp.remove('user');
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString('token', api.token ?? '');
      await sp.setString('user', jsonEncode(user!.toJson()));
    } catch (_) {}
  }
}
