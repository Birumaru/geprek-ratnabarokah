import 'config.dart';

double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;
int _i(dynamic v) => (v as num?)?.toInt() ?? 0;
bool _b(dynamic v) => v == true || v == 1;

class AppUser {
  final int id;
  final String nama, email, noHp, alamat, role;
  const AppUser({required this.id, required this.nama, required this.email, required this.noHp, required this.alamat, required this.role});
  bool get isAdmin => role == 'admin';
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: _i(j['id_user']),
        nama: j['nama'] as String? ?? '',
        email: j['email'] as String? ?? '',
        noHp: j['no_hp'] as String? ?? '',
        alamat: j['alamat'] as String? ?? '',
        role: j['role'] as String? ?? 'pelanggan',
      );
  Map<String, dynamic> toJson() => {'id_user': id, 'nama': nama, 'email': email, 'no_hp': noHp, 'alamat': alamat, 'role': role};
}

class Produk {
  final int id;
  final String nama, deskripsi, kategori, emoji;
  final double harga;
  final int stok;
  final bool favorit, punyaLevel;
  const Produk({required this.id, required this.nama, required this.deskripsi, required this.kategori, required this.emoji, required this.harga, required this.stok, required this.favorit, required this.punyaLevel});
  bool get tersedia => stok > 0;
  factory Produk.fromJson(Map<String, dynamic> j) => Produk(
        id: _i(j['id_produk']),
        nama: j['nama_produk'] as String? ?? '',
        deskripsi: j['deskripsi'] as String? ?? '',
        kategori: j['kategori'] as String? ?? 'Makanan',
        emoji: j['emoji'] as String? ?? '🍗',
        harga: _d(j['harga']),
        stok: _i(j['stok']),
        favorit: _b(j['favorit']),
        punyaLevel: _b(j['punya_level']),
      );
}

class CartItem {
  final int id, idProduk, jumlah, level, stok;
  final String nama, emoji;
  final double harga, subtotal;
  final bool punyaLevel;
  const CartItem({required this.id, required this.idProduk, required this.jumlah, required this.level, required this.stok, required this.nama, required this.emoji, required this.harga, required this.subtotal, required this.punyaLevel});
  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        id: _i(j['id_keranjang']),
        idProduk: _i(j['id_produk']),
        jumlah: _i(j['jumlah']),
        level: _i(j['level_sambal']),
        stok: _i(j['stok']),
        nama: j['nama_produk'] as String? ?? '',
        emoji: j['emoji'] as String? ?? '🍗',
        harga: _d(j['harga']),
        subtotal: _d(j['subtotal']),
        punyaLevel: _b(j['punya_level']),
      );
}

class Cart {
  final List<CartItem> items;
  final double subtotal, ongkir, total;
  const Cart({this.items = const [], this.subtotal = 0, this.ongkir = 0, this.total = 0});
  int get count => items.fold(0, (s, i) => s + i.jumlah);
  factory Cart.fromJson(Map<String, dynamic> j) => Cart(
        items: ((j['items'] as List?) ?? []).map((e) => CartItem.fromJson(e as Map<String, dynamic>)).toList(),
        subtotal: _d(j['subtotal']),
        ongkir: _d(j['ongkir']),
        total: _d(j['total']),
      );
}

class OrderItem {
  final String nama;
  final int jumlah, level;
  final double hargaSatuan, subtotal;
  final bool punyaLevel;
  const OrderItem({required this.nama, required this.jumlah, required this.level, required this.hargaSatuan, required this.subtotal, required this.punyaLevel});
  String get levelLabel => kLevelSambal[level] ?? '';
  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        nama: j['nama_produk'] as String? ?? '',
        jumlah: _i(j['jumlah']),
        level: _i(j['level_sambal']),
        hargaSatuan: _d(j['harga_satuan']),
        subtotal: _d(j['subtotal']),
        punyaLevel: _b(j['punya_level']),
      );
}

class TimelineStep {
  final String label;
  final bool done;
  const TimelineStep(this.label, this.done);
}

class Order {
  final int id;
  final String nomor, alamat, status, metode, statusBayar;
  final DateTime tanggal;
  final double subtotal, ongkir, total;
  final List<OrderItem> items;
  final List<TimelineStep> timeline;
  final String? namaPelanggan, hpPelanggan;
  const Order({required this.id, required this.nomor, required this.alamat, required this.status, required this.metode, required this.statusBayar, required this.tanggal, required this.subtotal, required this.ongkir, required this.total, required this.items, required this.timeline, this.namaPelanggan, this.hpPelanggan});
  bool get sudahBayar => statusBayar == 'Berhasil';
  String? get statusBerikut {
    final i = kStatusPesanan.indexOf(status);
    return (i >= 0 && i + 1 < kStatusPesanan.length) ? kStatusPesanan[i + 1] : null;
  }

  factory Order.fromJson(Map<String, dynamic> j) {
    final bayar = (j['pembayaran'] as Map?)?.cast<String, dynamic>() ?? {};
    final pel = (j['pelanggan'] as Map?)?.cast<String, dynamic>();
    return Order(
      id: _i(j['id_pesanan']),
      nomor: j['nomor'] as String? ?? '',
      alamat: j['alamat_pengiriman'] as String? ?? '',
      status: j['status'] as String? ?? '',
      metode: bayar['metode_pembayaran'] as String? ?? '',
      statusBayar: bayar['status_pembayaran'] as String? ?? '',
      tanggal: DateTime.tryParse(j['tanggal_pesan'] as String? ?? '')?.toLocal() ?? DateTime.now(),
      subtotal: _d(j['subtotal']),
      ongkir: _d(j['ongkir']),
      total: _d(j['total']),
      items: ((j['items'] as List?) ?? []).map((e) => OrderItem.fromJson(e as Map<String, dynamic>)).toList(),
      timeline: ((j['timeline'] as List?) ?? []).map((e) => TimelineStep((e as Map)['label'] as String, e['done'] == true)).toList(),
      namaPelanggan: pel?['nama'] as String?,
      hpPelanggan: pel?['no_hp'] as String?,
    );
  }
}

class Ringkasan {
  final Map<String, int> perStatus;
  final double pendapatan;
  final int totalProduk, totalPelanggan;
  const Ringkasan({required this.perStatus, required this.pendapatan, required this.totalProduk, required this.totalPelanggan});
  factory Ringkasan.fromJson(Map<String, dynamic> j) => Ringkasan(
        perStatus: ((j['pesanan_per_status'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, _i(v))),
        pendapatan: _d(j['pendapatan_selesai']),
        totalProduk: _i(j['total_produk']),
        totalPelanggan: _i(j['total_pelanggan']),
      );
}
