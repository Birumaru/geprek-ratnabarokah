import 'package:flutter_test/flutter_test.dart';
import 'package:geprek_ratna_barokah/models.dart';
import 'package:geprek_ratna_barokah/widgets/common.dart';

void main() {
  test('format rupiah', () {
    expect(rp(45000), 'Rp45.000');
    expect(rp(5000), 'Rp5.000');
    expect(rp(1234567), 'Rp1.234.567');
    expect(rp(0), 'Rp0');
  });

  test('Cart.fromJson menghitung total sesuai contoh SRS', () {
    final c = Cart.fromJson({
      'items': [
        {'id_keranjang': 1, 'id_produk': 1, 'jumlah': 2, 'level_sambal': 3, 'stok': 50, 'nama_produk': 'Ayam Geprek Original', 'emoji': '🍗', 'harga': 15000, 'subtotal': 30000, 'punya_level': 1},
        {'id_keranjang': 2, 'id_produk': 2, 'jumlah': 2, 'level_sambal': 1, 'stok': 90, 'nama_produk': 'Es Teh', 'emoji': '🧋', 'harga': 5000, 'subtotal': 10000, 'punya_level': 0},
      ],
      'subtotal': 40000,
      'ongkir': 5000,
      'total': 45000,
    });
    expect(c.count, 4);
    expect(c.total, 45000);
    expect(c.items.first.punyaLevel, isTrue);
    expect(c.items.last.punyaLevel, isFalse);
  });

  test('Order.statusBerikut mengikuti alur status', () {
    Order o(String s) => Order.fromJson({'id_pesanan': 1, 'nomor': 'BR0001', 'status': s, 'tanggal_pesan': '2026-11-17T09:00:00.000Z', 'pembayaran': {'metode_pembayaran': 'Cash', 'status_pembayaran': 'Belum Dibayar'}});
    expect(o('Menunggu Pembayaran').statusBerikut, 'Diproses');
    expect(o('Siap Diantar/Diambil').statusBerikut, 'Selesai');
    expect(o('Selesai').statusBerikut, isNull);
  });
}
