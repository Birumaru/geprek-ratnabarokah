import 'package:flutter/foundation.dart';
import '../api.dart';
import '../models.dart';

/// Keranjang pelanggan (sumber kebenaran tetap di server; ini cache tampilan).
class CartProvider extends ChangeNotifier {
  CartProvider(this.api);
  final ApiClient api;
  Cart cart = const Cart();

  Future<void> load() async {
    cart = Cart.fromJson(await api.get('/keranjang') as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> add(int idProduk, int jumlah, int level) async {
    cart = Cart.fromJson(await api.post('/keranjang', {'id_produk': idProduk, 'jumlah': jumlah, 'level_sambal': level}) as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> setJumlah(CartItem item, int jumlah) async {
    if (jumlah < 1) {
      cart = Cart.fromJson(await api.delete('/keranjang/${item.id}') as Map<String, dynamic>);
    } else {
      cart = Cart.fromJson(await api.put('/keranjang/${item.id}', {'jumlah': jumlah}) as Map<String, dynamic>);
    }
    notifyListeners();
  }

  void clearLocal() {
    cart = const Cart();
    notifyListeners();
  }
}
