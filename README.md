# SecondLap

Landing page dan katalog laptop second yang dibangun dengan Flutter Web. Produk contoh disimpan sebagai data lokal di `lib/data/laptops.dart`; gambar produk dimuat dari Unsplash dan tombol kontak membuka WhatsApp.

## Menjalankan dari VS Code

1. Pastikan Flutter SDK dan ekstensi **Flutter** serta **Dart** tersedia.
2. Buka folder `aplikasi_saya` di VS Code.
3. Jalankan `flutter pub get` di terminal project.
4. Pilih Chrome sebagai device, lalu jalankan `flutter run -d chrome`.

Atau tekan `F5`, lalu pilih konfigurasi Flutter/Chrome jika diminta.

## Struktur folder

```text
lib/
  data/
    laptops.dart          # Data produk contoh dan format harga
  models/
    laptop.dart           # Model data laptop
  screens/
    home_page.dart        # Halaman, navigasi, detail, about, dan kontak
  widgets/
    product_card.dart     # Card produk responsif
    promo_carousel.dart   # Carousel promo otomatis dan manual
  main.dart               # Theme dan entry point aplikasi
test/
  widget_test.dart        # Tes halaman dan detail katalog
web/
  index.html              # Judul dan metadata website
```

Tautan WhatsApp, alamat, dan akun media sosial di halaman saat ini berupa data contoh. Perbarui konstanta kontak pada `lib/screens/home_page.dart` sebelum website dipublikasikan.
