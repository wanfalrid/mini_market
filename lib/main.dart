// Penjelasan singkat:
// File ini adalah entry point utama (titik masuk) dari aplikasi Flutter.
// Di sini kita mendaftarkan 'CartProvider' di root aplikasi menggunakan 'ChangeNotifierProvider'
// agar state keranjang belanja dapat diakses secara global oleh seluruh widget di bawah pohon widget.
// Aplikasi ini diset menggunakan Material 3 dengan skema warna primer Indigo untuk tampilan premium.
// Rute beranda diatur langsung ke 'ProductListScreen'.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'screens/product_list_screen.dart';

void main() {
  runApp(
    // Mendaftarkan CartProvider di tingkat paling atas (root) aplikasi
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Commerce Cart System',
      // Menghilangkan banner debug di pojok kanan atas agar tampilan terasa premium
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          primary: Colors.indigo,
          secondary: Colors.indigoAccent,
          brightness: Brightness.light,
        ),
        // Kustomisasi global font dan visual AppBar
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      home: const ProductListScreen(),
    );
  }
}
