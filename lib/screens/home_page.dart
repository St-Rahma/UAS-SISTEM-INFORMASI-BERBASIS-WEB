import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app_state.dart';
import '../data/laptops.dart';
import '../models/laptop.dart';

const _navy = Color(0xFF10243A);
const _blue = Color(0xFF3578F6);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    context.read<AppState>().registerLaptops(laptops);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const CatalogPage(),
      const FavoritesPage(),
      const CartPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: _navy),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.laptop_mac, color: _blue, size: 32),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'SecondLaptop',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Beranda'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _index = 0);
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite_border),
                title: const Text('Favorit'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _index = 1);
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart_outlined),
                title: const Text('Keranjang'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _index = 2);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Profil'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _index = 3);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.school_outlined),
                title: const Text('Student Discount'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentDiscountPage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Riwayat Pesanan'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderHistoryPage(showAppBar: true),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Tentang Kami'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutPage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.contact_support_outlined),
                title: const Text('Kontak Kami'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ContactPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String query = '';
  String category = 'Semua';
  RangeValues priceRange = const RangeValues(2500000, 10000000);
  final PageController promoController = PageController(viewportFraction: .92);
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !promoController.hasClients) return;
      final next = ((promoController.page?.round() ?? 0) + 1) % 3;
      promoController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Semua',
      'LENOVO',
      'ASUS',
      'HP',
      'DELL',
      'ACER',
      'MACBOOK',
    ];
    final filtered = laptops.where((laptop) {
      final search = '${laptop.name} ${laptop.brand} ${laptop.processor}'
          .toLowerCase()
          .contains(query.toLowerCase());
      final categoryMatch = category == 'Semua' || laptop.brand == category;
      final priceMatch =
          laptop.price >= priceRange.start && laptop.price <= priceRange.end;
      return search && categoryMatch && priceMatch;
    }).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    tooltip: 'Menu',
                    icon: const Icon(Icons.menu),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _navy,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.laptop_mac, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SecondLaptop',
                          style: TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          'Laptop bekas berkualitas',
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentDiscountPage(),
                      ),
                    ),
                    icon: const Icon(Icons.school_outlined, color: _blue),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  hintText: 'Cari nama, merek, atau tipe laptop',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: const Icon(Icons.tune),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 142,
              child: PageView(
                controller: promoController,
                children: [
                  _PromoCard(
                    title: 'Diskon laptop hingga 30%',
                    subtitle: 'Pilihan unit terawat untuk setiap kebutuhan',
                    icon: Icons.percent,
                    color: const Color(0xFF153A67),
                  ),
                  _PromoCard(
                    title: 'Laptop khusus mahasiswa',
                    subtitle: 'Verifikasi KTM dan nikmati diskon 10%',
                    icon: Icons.school,
                    color: const Color(0xFF3578F6),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentDiscountPage(),
                      ),
                    ),
                  ),
                  _PromoCard(
                    title: 'Harga terjangkau',
                    subtitle: 'Kualitas diperiksa, garansi toko tersedia',
                    icon: Icons.verified,
                    color: const Color(0xFF286A52),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Kategori',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    'Rp${(priceRange.start / 1000000).toStringAsFixed(1)} jt',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: categories.map((item) {
                  final selected = item == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        item == 'MACBOOK'
                            ? 'MacBook'
                            : item == 'Semua'
                            ? 'Semua Laptop'
                            : item,
                      ),
                      selected: selected,
                      onSelected: (_) => setState(() => category = item),
                      selectedColor: _blue,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : _navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RangeSlider(
                values: priceRange,
                min: 2500000,
                max: 10000000,
                divisions: 15,
                labels: RangeLabels(
                  '${(priceRange.start / 1000000).toStringAsFixed(1)} jt',
                  '${(priceRange.end / 1000000).toStringAsFixed(1)} jt',
                ),
                onChanged: (values) => setState(() => priceRange = values),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _ProductCard(laptop: filtered[index]),
                childCount: filtered.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 292,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(icon, color: Colors.white, size: 58),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.laptop});

  final Laptop laptop;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailPage(laptop: laptop)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EDF4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: Image.network(
                        laptop.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFEAF0F7),
                          child: const Icon(
                            Icons.laptop_mac,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 7,
                    top: 7,
                    child: InkResponse(
                      onTap: () => state.toggleFavorite(laptop),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: Icon(
                          state.isFavorite(laptop)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: state.isFavorite(laptop) ? Colors.red : _navy,
                        ),
                      ),
                    ),
                  ),
                  if (laptop.badge != null)
                    Positioned(
                      left: 7,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          laptop.badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              laptop.brand,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              laptop.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _navy,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${laptop.ram} · ${laptop.storage}',
                              style: const TextStyle(
                                color: Color(0xFF67778A),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      _StockBadge(
                        stock: state.remainingStock(laptop),
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    formatRupiah(laptop.price),
                    style: const TextStyle(
                      color: _blue,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(laptop: laptop),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _blue,
                        side: const BorderSide(color: Color(0xFFDCE5F3)),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'Lihat Detail',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.stock, this.compact = false});

  final int stock;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 50 : 86,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 3 : 8,
        vertical: compact ? 5 : 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7EF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: compact
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            'Sisa stok',
            style: TextStyle(
              color: const Color(0xFF287A45),
              fontSize: compact ? 7 : 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '$stock unit',
            style: TextStyle(
              color: const Color(0xFF176B36),
              fontSize: compact ? 9 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({required this.laptop, super.key});

  final Laptop laptop;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            onPressed: () => state.toggleFavorite(laptop),
            icon: Icon(
              state.isFavorite(laptop) ? Icons.favorite : Icons.favorite_border,
            ),
            color: state.isFavorite(laptop) ? Colors.red : _navy,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          AspectRatio(
            aspectRatio: 1.28,
            child: Image.network(
              laptop.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFFEAF0F7),
                child: Icon(Icons.laptop_mac, size: 100, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            laptop.brand,
                            style: const TextStyle(
                              color: _blue,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            laptop.name,
                            style: const TextStyle(
                              color: _navy,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatRupiah(laptop.price),
                            style: const TextStyle(
                              color: _blue,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _StockBadge(stock: state.remainingStock(laptop)),
                  ],
                ),
                if (state.studentStatus == StudentStatus.verified) ...[
                  const SizedBox(height: 5),
                  Text(
                    'Harga mahasiswa: ${formatRupiah(laptop.price - laptop.price * 10 ~/ 100)}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  laptop.description,
                  style: const TextStyle(color: Colors.grey, height: 1.5),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(Icons.memory, 'Prosesor', laptop.processor),
                    _InfoChip(Icons.sd_storage, 'RAM', laptop.ram),
                    _InfoChip(Icons.storage, 'Storage', laptop.storage),
                    _InfoChip(Icons.aspect_ratio, 'Layar', laptop.screen),
                    _InfoChip(Icons.battery_full, 'Baterai', laptop.battery),
                    _InfoChip(Icons.check_circle, 'Kondisi', laptop.condition),
                  ],
                ),
                const SizedBox(height: 18),
                _DetailRow('Kondisi fisik', laptop.physicalCondition),
                _DetailRow('Kelengkapan', laptop.completeness),
                _DetailRow('Garansi', laptop.warranty),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  if (!state.addToCart(laptop)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.stockLimitMessage(laptop))),
                    );
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ditambahkan ke keranjang')),
                  );
                },
                child: const Text('Tambah ke Keranjang'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  if (!state.addToCart(laptop)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.stockLimitMessage(laptop))),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  );
                },
                child: const Text('Beli Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.sizeOf(context).width - 44) / 2,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: _blue),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 9)),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _navy,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _navy,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<AppState>().favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: favorites.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 58, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Belum ada laptop favorit'),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 292,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: favorites.length,
              itemBuilder: (_, index) => _ProductCard(laptop: favorites[index]),
            ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.cartItems;
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 130),
              children: [
                ...items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE8EDF4)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 78,
                            height: 78,
                            child: Image.network(
                              item.laptop.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.laptop_mac),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.laptop.name,
                                style: const TextStyle(
                                  color: _navy,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatRupiah(item.laptop.price),
                                style: const TextStyle(
                                  color: _blue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  _QtyButton(
                                    icon: Icons.remove,
                                    onTap: () =>
                                        state.changeQuantity(item.laptop, -1),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  _QtyButton(
                                    icon: Icons.add,
                                    onTap: () {
                                      if (!state.changeQuantity(
                                        item.laptop,
                                        1,
                                      )) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  state.stockLimitMessage(
                                                    item.laptop,
                                                  ),
                                                ),
                                              ),
                                            );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _StockBadge(
                              stock: state.remainingStock(item.laptop),
                              compact: true,
                            ),
                            IconButton(
                              onPressed: () =>
                                  state.removeFromCart(item.laptop),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.studentStatus == StudentStatus.verified)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF7F0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Diskon mahasiswa 10% aktif: -${formatRupiah(state.studentDiscount)}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
      bottomSheet: items.isEmpty
          ? null
          : Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Harga',
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        formatRupiah(
                          state.cartSubtotal - state.studentDiscount,
                        ),
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CheckoutPage()),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F4F8),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 16, color: _navy),
      ),
    );
  }
}

class StudentDiscountPage extends StatelessWidget {
  const StudentDiscountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Student Discount')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school, color: Colors.white, size: 40),
                SizedBox(height: 14),
                Text(
                  'Diskon Spesial 10%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Tunjukkan KTM dan dapatkan harga khusus mahasiswa.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _statusText(state.studentStatus),
            style: TextStyle(
              color: _statusColor(state.studentStatus),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (state.studentInfo != null)
            Card(
              child: ListTile(
                title: Text(state.studentInfo!.name),
                subtitle: Text(
                  '${state.studentInfo!.nim}\n${state.studentInfo!.university} · ${state.studentInfo!.studyProgram}',
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Verifikasi pada versi demo merupakan simulasi dan tidak membuktikan identitas mahasiswa secara otomatis.',
            style: TextStyle(color: Colors.grey, height: 1.5),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: state.studentStatus == StudentStatus.pending
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentVerificationPage(),
                    ),
                  ),
            child: Text(
              state.studentStatus == StudentStatus.verified
                  ? 'Verifikasi Ulang'
                  : 'Verifikasi Sekarang',
            ),
          ),
        ],
      ),
    );
  }
}

String _statusText(StudentStatus status) {
  switch (status) {
    case StudentStatus.notVerified:
      return 'Belum Diverifikasi';
    case StudentStatus.pending:
      return 'Sedang Diverifikasi';
    case StudentStatus.verified:
      return 'Terverifikasi';
    case StudentStatus.rejected:
      return 'Verifikasi Ditolak';
  }
}

Color _statusColor(StudentStatus status) {
  switch (status) {
    case StudentStatus.notVerified:
      return Colors.grey;
    case StudentStatus.pending:
      return Colors.orange;
    case StudentStatus.verified:
      return Colors.green;
    case StudentStatus.rejected:
      return Colors.red;
  }
}

class StudentVerificationPage extends StatefulWidget {
  const StudentVerificationPage({super.key});

  @override
  State<StudentVerificationPage> createState() =>
      _StudentVerificationPageState();
}

class _StudentVerificationPageState extends State<StudentVerificationPage> {
  final name = TextEditingController();
  final nim = TextEditingController();
  final university = TextEditingController();
  final studyProgram = TextEditingController();
  XFile? ktm;
  Uint8List? ktmBytes;
  bool approve = true;

  Future<void> pickKtm(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        ktm = file;
        ktmBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Foto KTM gagal dipilih')));
    }
  }

  @override
  void dispose() {
    name.dispose();
    nim.dispose();
    university.dispose();
    studyProgram.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi KTM')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _TextField(name, 'Nama lengkap'),
          _TextField(nim, 'NIM', keyboardType: TextInputType.number),
          _TextField(university, 'Nama universitas'),
          _TextField(studyProgram, 'Program studi'),
          const SizedBox(height: 10),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDDE4ED)),
            ),
            child: ktm == null
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 44,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text('Foto KTM belum dipilih'),
                      ],
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: ktmBytes == null
                        ? const Center(child: CircularProgressIndicator())
                        : Image.memory(ktmBytes!, fit: BoxFit.cover),
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => pickKtm(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => pickKtm(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Simulasi hasil pemeriksaan',
            style: TextStyle(color: _navy, fontWeight: FontWeight.w800),
          ),
          RadioListTile<bool>(
            value: true,
            groupValue: approve,
            title: const Text('Setujui verifikasi'),
            onChanged: (value) => setState(() => approve = value ?? true),
          ),
          RadioListTile<bool>(
            value: false,
            groupValue: approve,
            title: const Text('Tolak verifikasi'),
            onChanged: (value) => setState(() => approve = value ?? false),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              if ([
                    name.text,
                    nim.text,
                    university.text,
                    studyProgram.text,
                  ].any((text) => text.trim().isEmpty) ||
                  ktm == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Lengkapi identitas dan unggah foto KTM'),
                  ),
                );
                return;
              }
              state.submitStudentVerification(
                StudentInfo(
                  name: name.text,
                  nim: nim.text,
                  university: university.text,
                  studyProgram: studyProgram.text,
                ),
              );
              Future.delayed(const Duration(milliseconds: 700), () {
                state.resolveStudentVerification(approve);
                if (context.mounted) Navigator.pop(context);
              });
            },
            child: const Text('Kirim Verifikasi'),
          ),
        ],
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField(this.controller, this.label, {this.keyboardType});
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final province = TextEditingController();
  final city = TextEditingController();
  final postalCode = TextEditingController();
  final note = TextEditingController();
  late final String _paymentReference =
      'SL-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
  String? payment;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    province.dispose();
    city.dispose();
    postalCode.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    const shipping = 25000;
    final total = state.cartSubtotal - state.studentDiscount + shipping;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          const Text(
            'Data Pembeli',
            style: TextStyle(
              color: _navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _TextField(name, 'Nama lengkap'),
          _TextField(phone, 'Nomor telepon', keyboardType: TextInputType.phone),
          _TextField(address, 'Alamat lengkap'),
          _TextField(province, 'Provinsi'),
          _TextField(city, 'Kota/Kabupaten'),
          _TextField(
            postalCode,
            'Kode pos',
            keyboardType: TextInputType.number,
          ),
          _TextField(note, 'Catatan pembelian (opsional)'),
          const SizedBox(height: 10),
          const Text(
            'Ringkasan Pesanan',
            style: TextStyle(
              color: _navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...state.cartItems.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: Image.network(item.laptop.imageUrl, fit: BoxFit.cover),
                ),
              ),
              title: Text(
                item.laptop.name,
                style: const TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '${item.quantity} x ${formatRupiah(item.laptop.price)}',
              ),
              trailing: Text(formatRupiah(item.laptop.price * item.quantity)),
            ),
          ),
          const Divider(),
          _CheckoutRow('Subtotal', state.cartSubtotal),
          if (state.studentDiscount > 0)
            _CheckoutRow(
              'Diskon mahasiswa',
              -state.studentDiscount,
              valueColor: Colors.green,
            ),
          _CheckoutRow('Ongkos kirim', shipping),
          const Divider(),
          _CheckoutRow('Total pembayaran', total),
          const SizedBox(height: 16),
          const Text(
            'Metode Pembayaran',
            style: TextStyle(
              color: _navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          ...['Transfer Bank', 'E-Wallet', 'COD (Bayar di Tempat)'].map(
            (method) => RadioListTile<String>(
              value: method,
              groupValue: payment,
              title: Text(method),
              onChanged: (value) => setState(() => payment = value),
            ),
          ),
          if (payment == 'Transfer Bank' || payment == 'E-Wallet')
            _CheckoutPaymentQr(
              paymentMethod: payment!,
              amount: total,
              reference: _paymentReference,
            ),
        ],
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => _confirm(context, state, total),
            child: const Text('Konfirmasi Pesanan'),
          ),
        ),
      ),
    );
  }

  void _confirm(BuildContext context, AppState state, int total) {
    if ([
          name.text,
          phone.text,
          address.text,
          province.text,
          city.text,
          postalCode.text,
        ].any((text) => text.trim().isEmpty) ||
        payment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi data pembeli dan pilih metode pembayaran'),
        ),
      );
      return;
    }
    final snapshot = state.cartItems
        .map((item) => CartItem(item.laptop, item.quantity))
        .toList();
    final studentDiscount = state.studentDiscount;
    final order = OrderRecord(
      number: _paymentReference,
      date: DateTime.now(),
      items: snapshot,
      paymentMethod: payment!,
      total: total,
      address:
          '${address.text}, ${city.text}, ${province.text} ${postalCode.text}',
      studentDiscount: studentDiscount,
    );
    final stockError = state.placeOrder(order);
    if (stockError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(stockError)));
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessPage(order: order, buyerName: name.text),
      ),
    );
  }
}

class _CheckoutPaymentQr extends StatelessWidget {
  const _CheckoutPaymentQr({
    required this.paymentMethod,
    required this.amount,
    required this.reference,
  });

  final String paymentMethod;
  final int amount;
  final String reference;

  @override
  Widget build(BuildContext context) {
    final qrData = Uri(
      scheme: 'secondlaptop',
      host: 'payment',
      queryParameters: {
        'reference': reference,
        'amount': amount.toString(),
        'method': paymentMethod,
      },
    ).toString();

    return Card(
      margin: const EdgeInsets.only(top: 12, bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'QR Pembayaran $paymentMethod (Demo)',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text('Nomor referensi: $reference'),
            Text('Jumlah: ${formatRupiah(amount)}'),
            const SizedBox(height: 12),
            QrImageView(
              data: qrData,
              size: 220,
              backgroundColor: Colors.white,
              semanticsLabel: 'QR pembayaran demo untuk $paymentMethod',
            ),
            const SizedBox(height: 8),
            const Text(
              'QR ini hanya simulasi checkout dan belum terhubung ke rekening '
              'atau QRIS. Pembayaran nyata memerlukan integrasi penyedia pembayaran.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutRow extends StatelessWidget {
  const _CheckoutRow(this.label, this.amount, {this.valueColor});
  final String label;
  final int amount;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            amount < 0
                ? '-${formatRupiah(amount.abs())}'
                : formatRupiah(amount),
            style: TextStyle(
              color: valueColor ?? _navy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({
    required this.order,
    required this.buyerName,
    super.key,
  });
  final OrderRecord order;
  final String buyerName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Berhasil'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          const CircleAvatar(
            radius: 43,
            backgroundColor: Color(0xFFE7F7EF),
            child: Icon(Icons.check_rounded, color: Colors.green, size: 54),
          ),
          const SizedBox(height: 14),
          const Text(
            'Pesanan Berhasil Dibuat!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _navy,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SuccessRow('Nomor Pesanan', order.number),
                  _SuccessRow(
                    'Tanggal',
                    '${order.date.day}/${order.date.month}/${order.date.year}',
                  ),
                  _SuccessRow('Nama Pembeli', buyerName),
                  _SuccessRow('Metode Pembayaran', order.paymentMethod),
                  _SuccessRow('Alamat', order.address),
                  if (order.studentDiscount > 0)
                    _SuccessRow(
                      'Diskon Mahasiswa',
                      '-${formatRupiah(order.studentDiscount)}',
                      valueColor: Colors.green,
                    ),
                  const Divider(),
                  for (final item in order.items)
                    _SuccessRow(
                      item.laptop.name,
                      '${item.quantity} x ${formatRupiah(item.laptop.price)}',
                    ),
                  const Divider(),
                  _SuccessRow(
                    'Total Pembayaran',
                    formatRupiah(order.total),
                    valueColor: _blue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Kembali ke Beranda'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => OrderHistoryPage(showAppBar: true),
              ),
            ),
            child: const Text('Lihat Detail Pesanan'),
          ),
        ],
      ),
    );
  }
}

class _SuccessRow extends StatelessWidget {
  const _SuccessRow(this.label, this.value, {this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? _navy,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 31,
                backgroundColor: Color(0xFFE6EEF9),
                child: Icon(Icons.person, color: _blue, size: 34),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengguna SecondLaptop',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Akun demo',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE8EDF4)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified, color: _statusColor(state.studentStatus)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status Mahasiswa',
                        style: TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                      Text(
                        _statusText(state.studentStatus),
                        style: TextStyle(
                          color: _statusColor(state.studentStatus),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.school_outlined,
            title: 'Student Discount',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentDiscountPage()),
            ),
          ),
          _ProfileTile(
            icon: Icons.receipt_long_outlined,
            title: 'Riwayat Pesanan',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const OrderHistoryPage(showAppBar: true),
              ),
            ),
          ),
          _ProfileTile(
            icon: Icons.info_outline,
            title: 'Tentang SecondLaptop',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutPage()),
            ),
          ),
          _ProfileTile(
            icon: Icons.contact_phone_outlined,
            title: 'Kontak Kami',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContactPage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8EDF4)),
      ),
      child: ListTile(
        leading: Icon(icon, color: _blue),
        title: Text(
          title,
          style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({required this.showAppBar, super.key});
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppState>().orders;
    final body = orders.isEmpty
        ? const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.receipt_long_outlined, size: 58, color: Colors.grey),
                SizedBox(height: 12),
                Text('Belum ada riwayat pesanan'),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (_, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.number,
                            style: const TextStyle(
                              color: _navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4DC),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Menunggu Pembayaran',
                              style: TextStyle(
                                color: Color(0xFF9A6A00),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${order.date.day}/${order.date.month}/${order.date.year}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                      const Divider(),
                      for (final item in order.items)
                        Text(
                          '${item.quantity}x ${item.laptop.name}',
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.paymentMethod,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            formatRupiah(order.total),
                            style: const TextStyle(
                              color: _blue,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
    return showAppBar
        ? Scaffold(
            appBar: AppBar(title: const Text('Riwayat Pesanan')),
            body: body,
          )
        : body;
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Kami')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 190,
              child: Image.network(
                'https://images.unsplash.com/photo-1522071820081-009f0129c71c?auto=format&fit=crop&w=1000&q=85',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Profil SecondLaptop',
            style: TextStyle(
              color: _navy,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'SecondLaptop membantu mahasiswa, pelajar, pekerja, dan keluarga mendapatkan laptop bekas berkualitas dengan harga bersahabat.',
            style: TextStyle(color: Colors.grey, height: 1.6),
          ),
          const SizedBox(height: 16),
          const Text(
            'Visi & Misi',
            style: TextStyle(
              color: _navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Menjadi pilihan terpercaya untuk perangkat bekas berkualitas. Kami memastikan pengecekan kondisi, transparansi informasi, harga wajar, dan pelayanan ramah.',
            style: TextStyle(color: Colors.grey, height: 1.6),
          ),
          const SizedBox(height: 16),
          const _BenefitTile(
            Icons.fact_check,
            'Pengecekan Unit',
            'Fungsi utama laptop diperiksa sebelum dijual.',
          ),
          const _BenefitTile(
            Icons.visibility,
            'Informasi Jujur',
            'Kondisi dan kelengkapan dijelaskan sejelas mungkin.',
          ),
          const _BenefitTile(
            Icons.shield,
            'Garansi Toko',
            'Setiap unit dilengkapi garansi sesuai ketentuan toko.',
          ),
        ],
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  const _BenefitTile(this.icon, this.title, this.detail);
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: _blue),
        title: Text(
          title,
          style: const TextStyle(color: _navy, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(detail),
      ),
    );
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kontak Kami')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _ContactTile(Icons.phone, 'Telepon', '0812-3456-7890'),
          _ContactTile(Icons.email_outlined, 'Email', 'halo@secondlaptop.id'),
          _ContactTile(
            Icons.location_on_outlined,
            'Alamat',
            'Jl. Asia Afrika No. 88, Bandung',
          ),
          _ContactTile(
            Icons.schedule,
            'Jam Operasional',
            'Senin–Sabtu, 08.00–19.00 WIB',
          ),
          _ContactTile(
            Icons.camera_alt_outlined,
            'Instagram',
            '@secondlaptop.id',
          ),
          _ContactTile(Icons.facebook, 'Facebook', 'SecondLaptop Indonesia'),
          _ContactTile(Icons.music_note, 'TikTok', '@secondlaptop'),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile(this.icon, this.title, this.value);
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF1FC),
          child: Icon(icon, color: _blue, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
