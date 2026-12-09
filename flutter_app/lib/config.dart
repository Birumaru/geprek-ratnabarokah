import 'package:flutter/material.dart';

/// Alamat backend. Ubah lewat: flutter run --dart-define=API_URL=http://192.168.1.10:3000
/// - Emulator Android  : http://10.0.2.2:3000 (default)
/// - HP fisik          : IP laptop di jaringan yang sama, mis. http://192.168.1.10:3000
/// - Flutter web / iOS sim: http://localhost:3000
const String kApiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

/// Dipakai untuk kembali ke halaman akar saat sesi berakhir.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

const Map<int, String> kLevelSambal = {
  1: 'Tidak terlalu pedas',
  2: 'Pedas',
  3: 'Sangat pedas',
  4: 'Extra pedas',
};
const List<String> kMetodePembayaran = ['Cash', 'Transfer', 'E-wallet'];
const List<String> kStatusPesanan = ['Menunggu Pembayaran', 'Diproses', 'Siap Diantar/Diambil', 'Selesai'];
