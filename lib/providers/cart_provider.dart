// Penjelasan singkat:
// File ini adalah State Provider ('CartProvider') yang menggunakan 'ChangeNotifier'.
// Berperan sebagai pusat logika aplikasi untuk mengelola keranjang belanja (tambah, hapus,
// ubah kuantitas, hitung total harga belanjaan beserta simulasi biaya admin/ongkir, dan checkout).
// File ini juga menyimpan daftar produk tiruan (dummy products) untuk ditampilkan di halaman utama.

import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  // Daftar item di keranjang belanja
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  // Daftar produk dummy yang tersedia di aplikasi
  final List<Product> _availableProducts = const [
    Product(
      id: 'p1',
      name: 'MacBook Air M3 13"',
      price: 18499000,
      description: 'Supercharged by Apple M3 chip, 8GB Unified Memory, 256GB SSD.',
      category: 'Gadget',
      emoji: '💻',
    ),
    Product(
      id: 'p2',
      name: 'iPhone 15 Pro Max',
      price: 22999000,
      description: 'Titanium design, A17 Pro chip, 5x Telephoto camera, 256GB.',
      category: 'Gadget',
      emoji: '📱',
    ),
    Product(
      id: 'p3',
      name: 'Sony WH-1000XM5',
      price: 4999000,
      description: 'Industry-leading noise canceling wireless headphones, Black.',
      category: 'Audio',
      emoji: '🎧',
    ),
    Product(
      id: 'p4',
      name: 'Mechanical Keyboard GMMK 2',
      price: 1850000,
      description: 'Compact 96% mechanical keyboard with customizable RGB backlighting.',
      category: 'Accessories',
      emoji: '⌨️',
    ),
    Product(
      id: 'p5',
      name: 'Nike Air Jordan 1 Retro',
      price: 2499000,
      description: 'Classic high-top basketball sneaker in varsity red and black.',
      category: 'Fashion',
      emoji: '👟',
    ),
    Product(
      id: 'p6',
      name: 'Espresso Coffee Maker',
      price: 3200000,
      description: '15-bar pressure professional espresso machine with steam wand.',
      category: 'Home Appliances',
      emoji: '☕',
    ),
    Product(
      id: 'p7',
      name: 'Ergonomic Office Chair',
      price: 2750000,
      description: 'High-back desk chair with lumbar support and 3D armrests.',
      category: 'Furniture',
      emoji: '🪑',
    ),
    Product(
      id: 'p8',
      name: 'Stainless Steel Tumbler 1L',
      price: 450000,
      description: 'Double-walled vacuum insulated water bottle, keeps cold for 24h.',
      category: 'Kitchenware',
      emoji: '🥤',
    ),
  ];

  List<Product> get availableProducts => _availableProducts;

  // Menghitung jumlah total unit barang di keranjang
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  // Menghitung subtotal harga seluruh barang
  double get subtotalPrice => _items.fold(0, (sum, item) => sum + item.totalPrice);

  // Simulasi biaya pengiriman (gratis jika subtotal di atas Rp 5.000.000)
  double get shippingFee {
    if (_items.isEmpty) return 0;
    return subtotalPrice > 5000000 ? 0 : 25000;
  }

  // Biaya jasa aplikasi/admin
  double get serviceFee => _items.isEmpty ? 0 : 2000;

  // Menghitung grand total keseluruhan
  double get grandTotalPrice => subtotalPrice + shippingFee + serviceFee;

  // Menambahkan produk ke keranjang belanja
  void addToCart(Product product) {
    // Cari apakah produk sudah ada di keranjang
    final index = _items.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      // Jika sudah ada, tambahkan kuantitasnya
      _items[index].quantity++;
    } else {
      // Jika belum ada, masukkan sebagai item baru
      _items.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  // Menambah kuantitas item berdasarkan ID produk
  void incrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  // Mengurangi kuantitas item berdasarkan ID produk
  void decrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        // Jika kuantitas tinggal 1, kurangi lagi berarti menghapus item tersebut
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Menghapus produk dari keranjang belanja secara langsung
  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  // Simulasi checkout: membersihkan keranjang setelah transaksi sukses
  void checkout() {
    _items.clear();
    notifyListeners();
  }
}
