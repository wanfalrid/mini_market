// Penjelasan singkat:
// File ini mendefinisikan model data 'CartItem' yang digunakan untuk merepresentasikan
// barang yang berada di dalam keranjang belanja. Model ini membungkus objek 'Product'
// dan menyimpan jumlah ('quantity') produk tersebut, serta menyediakan properti 'totalPrice'
// untuk menghitung total harga item tersebut secara otomatis (harga produk x jumlah).

import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  // Getter untuk menghitung total harga dari item keranjang ini
  double get totalPrice => product.price * quantity;
}
