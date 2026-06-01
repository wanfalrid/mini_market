# 🛒 E-Commerce Cart System — Mini Projek Flutter

Aplikasi ini adalah tugas kuliah sistem keranjang belanja (cart system) e-commerce sederhana yang dibangun menggunakan framework **Flutter** dengan memanfaatkan **Provider (ChangeNotifier)** sebagai pustaka pengelolaan state (state management).

Aplikasi didesain secara premium menggunakan **Material 3**, berpenampilan rapi dengan gradien modern, bayangan halus, dan ilustrasi berbasis emoji berkualitas tinggi.

---

## ✨ Fitur Utama

1. **Product List (Katalog Produk)**
   * Menampilkan daftar produk tiruan (dummy products) dalam bentuk Grid View dua kolom yang elegan.
   * Terdapat *header banner* promo dinamis dan status diskon.
   * Dilengkapi badge kuantitas belanja di AppBar yang ter-update secara reaktif.
   * Tombol tambah barang dengan feedback visual instan menggunakan *floating Snackbar*.

2. **Cart Page (Halaman Keranjang)**
   * Daftar item belanja yang aktif.
   * Fitur pengaturan kuantitas (`tambah` / `kurang`) item langsung di dalam baris keranjang.
   * Gestur geser untuk menghapus (*Swipe-to-Dismiss*) item dari keranjang dengan efek transisi merah yang intuitif.

3. **Total Calculation & Checkout (Kalkulasi Tagihan & Simulasi Bayar)**
   * Kalkulasi otomatis rincian biaya: **Subtotal**, **Biaya Layanan/Admin**, **Biaya Pengiriman (Ongkir)**, serta **Grand Total**.
   * Aturan Ongkir Dinamis: **Gratis Ongkir** secara otomatis jika total belanja melebihi **Rp 5.000.000**.
   * Simulasi pembayaran interaktif: menampilkan *loading spinner* disusul dengan kemunculan struk kuitansi digital (*Receipt Dialog*) sukses belanja dan pengosongan isi keranjang setelahnya.

---

## 🛠️ Aturan Teknis (Kriteria Tugas)

* **State Management:** Menggunakan package `provider` dengan mengimplementasikan subclass `ChangeNotifier` dan pemanggilan `notifyListeners()` setiap kali state berubah.
* **Watch Mode (`context.watch<CartProvider>()`):** Digunakan di dalam metode `build()` pada komponen yang harus melakukan render ulang secara dinamis (seperti badge angka keranjang dan rincian harga).
* **Read Mode (`context.read<CartProvider>()`):** Digunakan untuk mengeksekusi metode sekali jalan/event handler tanpa memantau perubahan state secara terus menerus (seperti tombol `Add to Cart`, tombol kuantitas, dan konfirmasi checkout).
* **Format Mata Uang:** Format rupiah menggunakan package `intl` dengan instansiasi `NumberFormat.currency` ber-locale `id_ID` (hasil output: `RpXX.XXX.XXX`).
* **Root Provider Registry:** `CartProvider` didaftarkan di tingkat tertinggi (root) aplikasi pada `main.dart` melalui `ChangeNotifierProvider`.

---

## 📁 Struktur Berkas

Berikut adalah rincian tata letak berkas utama di dalam direktori `lib/`:

```text
lib/
├── models/
│   ├── product.dart          # Kelas cetak biru informasi produk
│   └── cart_item.dart        # Representasi produk beserta jumlah belanjanya
├── providers/
│   └── cart_provider.dart    # Pusat logika state, kelola data cart & dummy products
├── screens/
│   ├── product_list_screen.dart # Katalog produk GridView & Header promo
│   └── cart_screen.dart         # Detail list belanja, rincian harga & simulasi checkout
└── main.dart                 # Inisialisasi awal program & konfigurasi tema Indigo
```

Setiap file di atas telah dilengkapi dengan **penjelasan singkat berbahasa Indonesia** di bagian paling atas berkas untuk memudahkan pemahaman kode saat pengumpulan tugas.

---

## 🚀 Cara Menjalankan Aplikasi

Pastikan komputer Anda sudah terinstal Flutter SDK dengan benar. Jalankan perintah berikut di CMD/Terminal dalam folder proyek ini:

1. **Unduh seluruh dependensi (`provider` dan `intl`):**
   ```bash
   flutter pub get
   ```

2. **Jalankan aplikasi (emulator/web/desktop browser):**
   ```bash
   flutter run
   ```

3. **Jalankan analisis kode untuk memastikan penulisan bersih dan bebas warning:**
   ```bash
   flutter analyze
   ```
