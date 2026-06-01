// Penjelasan singkat:
// File ini mendefinisikan model data 'Product' yang merepresentasikan produk di toko e-commerce.
// Model ini menyimpan properti penting seperti ID, nama, harga, deskripsi, kategori, serta emoji
// yang digunakan sebagai representasi visual produk secara instan tanpa memerlukan aset gambar eksternal.

class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String category;
  final String emoji; // Emoji digunakan sebagai visualisasi produk yang premium dan ringan

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.category,
    required this.emoji,
  });
}
