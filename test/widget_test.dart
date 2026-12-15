import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aplikasi_saya/main.dart';
import 'package:aplikasi_saya/app_state.dart';
import 'package:aplikasi_saya/data/laptops.dart';
import 'package:aplikasi_saya/screens/home_page.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  test('cart and checkout enforce remaining stock', () {
    final state = AppState()..registerLaptops(laptops);
    final laptop = laptops.first;

    for (var quantity = 0; quantity < laptop.stock; quantity++) {
      expect(state.addToCart(laptop), isTrue);
    }
    expect(state.addToCart(laptop), isFalse);
    expect(state.changeQuantity(laptop, 1), isFalse);
    expect(state.cartItems.single.quantity, laptop.stock);

    OrderRecord createOrder(int quantity) => OrderRecord(
      number: 'stock-test',
      date: DateTime(2026),
      items: [CartItem(laptop, quantity)],
      paymentMethod: 'COD',
      total: laptop.price * quantity,
      address: 'Alamat tes',
      studentDiscount: 0,
    );

    expect(state.placeOrder(createOrder(laptop.stock + 1)), isNotNull);
    expect(state.remainingStock(laptop), laptop.stock);
    expect(state.placeOrder(createOrder(laptop.stock)), isNull);
    expect(state.remainingStock(laptop), 0);
    expect(state.cartItems, isEmpty);
  });

  testWidgets('cart notifies when a customer exceeds available stock', (
    tester,
  ) async {
    final state = AppState()..registerLaptops(laptops);
    final laptop = laptops.first;
    for (var quantity = 0; quantity < laptop.stock; quantity++) {
      state.addToCart(laptop);
    }

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: CartPage()),
      ),
    );
    expect(find.text('Sisa stok'), findsOneWidget);
    expect(find.text('5 unit'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text(state.stockLimitMessage(laptop)), findsOneWidget);
    expect(state.cartItems.single.quantity, laptop.stock);
  });

  testWidgets('buy now notifies when the cart already reached stock', (
    tester,
  ) async {
    final state = AppState()..registerLaptops(laptops);
    final laptop = laptops.first;
    for (var quantity = 0; quantity < laptop.stock; quantity++) {
      state.addToCart(laptop);
    }

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(home: ProductDetailPage(laptop: laptop)),
      ),
    );
    await tester.tap(find.text('Beli Sekarang'));
    await tester.pump();

    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text(state.stockLimitMessage(laptop)), findsOneWidget);
    expect(state.cartItems.single.quantity, laptop.stock);
  });

  testWidgets('landing page displays the SecondLap catalog', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const SecondLaptopApp(),
      ),
    );

    expect(find.text('SecondLaptop'), findsWidgets);
    expect(find.text('ASUS'), findsWidgets);
  });

  testWidgets('product details can be opened from the catalog', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: MaterialApp(home: ProductDetailPage(laptop: laptops.first)),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Sisa stok'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('Sisa stok'), findsOneWidget);
    expect(find.text('5 unit'), findsOneWidget);
  });

  testWidgets('digital payment selection displays a payment QR', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: CheckoutPage()),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Transfer Bank'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Transfer Bank'));
    await tester.pumpAndSettle();

    expect(find.text('QR Pembayaran Transfer Bank (Demo)'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
  });
}
