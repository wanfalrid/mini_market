// Penjelasan singkat:
// File ini berisi pengujian unit sederhana (widget test) untuk memverifikasi
// bahwa aplikasi utama 'MyApp' dapat dirender dengan benar tanpa memicu error.
// Pengujian ini mencari teks 'GigaShop' di halaman beranda.

import 'package:flutter_test/flutter_test.dart';
import 'package:mini_market/main.dart';

void main() {
  testWidgets('Smoke test aplikasi mini market', (WidgetTester tester) async {
    // Memuat aplikasi dan melakukan trigger satu frame
    await tester.pumpWidget(const MyApp());

    // Memverifikasi bahwa judul toko 'GigaShop' muncul di layar
    expect(find.text('GigaShop'), findsOneWidget);
  });
}
