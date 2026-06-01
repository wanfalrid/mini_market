// Penjelasan singkat:
// File ini mendefinisikan halaman keranjang belanja ('CartScreen').
// Halaman ini menampilkan daftar item belanjaan yang aktif, kontrol jumlah (+ dan -),
// gestur geser (Dismissible) untuk menghapus barang dari keranjang, rincian biaya (Subtotal,
// Ongkos Kirim dengan indikator gratis ongkir dinamis, dan Biaya Layanan), serta tombol Checkout.
// Kami menggunakan 'context.watch<CartProvider>()' di dalam 'build' untuk melakukan render ulang
// otomatis setiap kali data keranjang berubah. Tombol tambah, kurang, hapus, dan checkout menggunakan
// 'context.read<CartProvider>()' untuk memanggil fungsi secara independen.
// Halaman ini juga menyertakan simulasi checkout premium berupa loading indikator diikuti dialog kuitansi pembelian.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Memantau perubahan state pada CartProvider agar widget ter-rebuild secara otomatis
    final cartProvider = context.watch<CartProvider>();
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Keranjang Belanja',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Tombol cepat untuk mengosongkan keranjang belanja
          if (cartProvider.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              tooltip: 'Kosongkan Keranjang',
              onPressed: () {
                _showClearConfirmation(context);
              },
            ),
        ],
      ),
      body: cartProvider.items.isEmpty
          ? _buildEmptyState(context)
          : Column(
              children: [
                // Info gratis ongkir dinamis
                _buildShippingBanner(cartProvider, currencyFormat),
                // Daftar item belanja
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: cartProvider.items.length,
                    itemBuilder: (context, index) {
                      final item = cartProvider.items[index];
                      // Menambahkan efek geser (Dismissible) untuk menghapus barang
                      return Dismissible(
                        key: Key(item.product.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_forever, color: Colors.white, size: 28),
                        ),
                        onDismissed: (direction) {
                          // Menghapus barang (aksi sekali jalan menggunakan context.read)
                          context.read<CartProvider>().removeItem(item.product.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${item.product.name} dihapus dari keranjang.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: _buildCartItemCard(context, item, currencyFormat),
                      );
                    },
                  ),
                ),
                // Panel Rincian Pembayaran
                _buildSummaryPanel(context, cartProvider, currencyFormat),
              ],
            ),
    );
  }

  // Tampilan halaman ketika keranjang kosong
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                shape: BoxShape.circle,
              ),
              child: const Text(
                '🛒',
                style: TextStyle(fontSize: 72),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Keranjang Belanja Kosong',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kamu belum menambahkan produk apa pun ke dalam keranjang. Yuk belanja sekarang!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Mulai Belanja'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Banner status pengiriman / gratis ongkir
  Widget _buildShippingBanner(CartProvider provider, NumberFormat formatter) {
    final bool isFreeShipping = provider.subtotalPrice > 5000000;
    final double remaining = 5000000 - provider.subtotalPrice;

    return Container(
      width: double.infinity,
      color: isFreeShipping ? Colors.emerald[50] : Colors.amber[50],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            isFreeShipping ? Icons.local_shipping : Icons.info_outline,
            color: isFreeShipping ? Colors.emerald[800] : Colors.amber[800],
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isFreeShipping
                  ? 'Selamat! Kamu berhak atas Gratis Ongkir otomatis.'
                  : 'Tambahkan ${formatter.format(remaining)} lagi untuk dapatkan Gratis Ongkir!',
              style: TextStyle(
                color: isFreeShipping ? Colors.emerald[800] : Colors.amber[900],
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu Tampilan Setiap Item Keranjang
  Widget _buildCartItemCard(BuildContext context, CartItem item, NumberFormat formatter) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Visual produk
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.indigo.shade50.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  item.product.emoji,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Detail teks produk
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.product.category,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatter.format(item.product.price),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
            // Kontrol penambah/pengurang jumlah
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tombol minus
                    _buildQtyButton(
                      icon: Icons.remove,
                      onPressed: () {
                        // Mengurangi kuantitas produk menggunakan context.read
                        context.read<CartProvider>().decrementQuantity(item.product.id);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    // Tombol plus
                    _buildQtyButton(
                      icon: Icons.add,
                      onPressed: () {
                        // Menambah kuantitas produk menggunakan context.read
                        context.read<CartProvider>().incrementQuantity(item.product.id);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Total harga untuk item ini
                Text(
                  'Total: ${formatter.format(item.totalPrice)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Kerangka tombol kuantitas
  Widget _buildQtyButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        shape: BoxShape.circle,
      ),
      child: IconButton(
        iconSize: 12,
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: Colors.black87),
        onPressed: onPressed,
      ),
    );
  }

  // Panel Ringkasan Pembayaran dan Tombol Checkout
  Widget _buildSummaryPanel(BuildContext context, CartProvider provider, NumberFormat formatter) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rincian subtotal
            _buildSummaryRow('Subtotal Produk', formatter.format(provider.subtotalPrice)),
            const SizedBox(height: 8),
            // Rincian ongkir
            _buildSummaryRow(
              'Biaya Pengiriman',
              provider.shippingFee == 0 ? 'Gratis' : formatter.format(provider.shippingFee),
              valueColor: provider.shippingFee == 0 ? Colors.emerald : Colors.black87,
            ),
            const SizedBox(height: 8),
            // Rincian biaya layanan
            _buildSummaryRow('Biaya Layanan', formatter.format(provider.serviceFee)),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(height: 1),
            ),
            // Total tagihan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Tagihan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  formatter.format(provider.grandTotalPrice),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Tombol checkout simulasi
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  _simulateCheckout(context, provider, formatter);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Bayar & Checkout',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Baris info ringkasan biaya
  Widget _buildSummaryRow(String label, String value, {Color valueColor = Colors.black87}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.w600, color: valueColor, fontSize: 13),
        ),
      ],
    );
  }

  // Dialog konfirmasi untuk mengosongkan keranjang
  void _showClearConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Kosongkan Keranjang?'),
          content: const Text('Apakah Anda yakin ingin menghapus semua barang dari keranjang belanja?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                // Bersihkan keranjang menggunakan context.read
                context.read<CartProvider>().checkout();
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Keranjang belanja telah dikosongkan.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Kosongkan', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Simulasi Animasi Checkout & Pembayaran
  void _simulateCheckout(BuildContext context, CartProvider provider, NumberFormat formatter) {
    // 1. Tampilkan Dialog Loading / Proses
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.indigo),
                  SizedBox(height: 16),
                  Text(
                    'Memproses Pembayaran...',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Mohon tunggu sebentar',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    // Kloning daftar barang keranjang sebelum dihapus untuk kepentingan tampilan kuitansi
    final purchasedItems = List<CartItem>.from(provider.items);
    final totalBill = provider.grandTotalPrice;

    // 2. Beri jeda 2 detik untuk menyimulasikan panggilan API pembayaran online
    Future.delayed(const Duration(seconds: 2), () {
      // Hilangkan dialog loading
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      // Bersihkan keranjang via provider (aksi sekali jalan menggunakan context.read)
      context.read<CartProvider>().checkout();

      // 3. Tampilkan Dialog Kuitansi Sukses (Receipt)
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (receiptContext) {
          final String orderId = 'GS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
          
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.zero,
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Sukses
                  Container(
                    width: double.infinity,
                    color: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: const Column(
                      children: [
                        Icon(Icons.check_circle_outline, color: Colors.white, size: 64),
                        SizedBox(height: 10),
                        Text(
                          'Checkout Sukses!',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                  // Isi Kuitansi
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            'KUITANSI PEMBELIAN SIMULASI',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildReceiptRow('Order ID', orderId),
                        _buildReceiptRow('Tanggal', DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())),
                        _buildReceiptRow('Metode Bayar', 'Simulasi Saldo'),
                        const Divider(height: 24),
                        
                        const Text(
                          'Barang yang dibeli:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        
                        // List barang yang dibeli
                        ...purchasedItems.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.product.emoji} ${item.product.name} (x${item.quantity})',
                                    style: const TextStyle(fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  formatter.format(item.totalPrice),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          );
                        }),
                        
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Terbayar',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              formatter.format(totalBill),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.indigo,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.shield, color: Colors.indigo, size: 16),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Pembayaran simulasi berhasil. Transaksi ini tidak memotong dana riil.',
                                  style: TextStyle(fontSize: 10, color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton(
                    onPressed: () {
                      // Tutup dialog kuitansi
                      Navigator.pop(receiptContext);
                      // Kembali ke Katalog Utama (Product List Screen)
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Selesai'),
                  ),
                ),
              ),
            ],
          );
        },
      );
    });
  }

  // Row helper untuk kuitansi
  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}
