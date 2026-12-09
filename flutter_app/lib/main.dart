import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api.dart';
import 'config.dart';
import 'providers/cart.dart';
import 'providers/session.dart';
import 'screens/admin/admin_home.dart';
import 'screens/home.dart';
import 'screens/login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GeprekApp());
}

class GeprekApp extends StatelessWidget {
  const GeprekApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiClient();
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider<Session>(create: (_) => Session(api)..init()),
        ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider(api)),
      ],
      child: MaterialApp(
        title: 'Geprek Ratna Barokah',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC8321E), primary: const Color(0xFFC8321E)),
          scaffoldBackgroundColor: const Color(0xFFFFF6E9),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFC8321E), foregroundColor: Colors.white),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        home: const _Root(),
      ),
    );
  }
}

/// Memilih halaman akar berdasarkan status login & peran.
class _Root extends StatefulWidget {
  const _Root();
  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  AppUserKey? _last;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Session>();
    if (!s.ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final key = AppUserKey(s.user?.id, s.user?.role);
    if (_last != null && _last != key) {
      // Pengguna berganti/logout: tutup semua halaman di atas akar.
      final cart = context.read<CartProvider>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.popUntil((r) => r.isFirst);
        cart.clearLocal();
      });
    }
    _last = key;
    final u = s.user;
    if (u == null) return const LoginScreen();
    return u.isAdmin ? const AdminHome() : const HomeScreen();
  }
}

class AppUserKey {
  const AppUserKey(this.id, this.role);
  final int? id;
  final String? role;
  @override
  bool operator ==(Object o) => o is AppUserKey && o.id == id && o.role == role;
  @override
  int get hashCode => Object.hash(id, role);
}
