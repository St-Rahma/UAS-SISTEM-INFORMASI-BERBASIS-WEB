import 'package:flutter/foundation.dart';

import 'models/laptop.dart';

enum StudentStatus { notVerified, pending, verified, rejected }

class CartItem {
  CartItem(this.laptop, this.quantity);

  final Laptop laptop;
  int quantity;
}

class StudentInfo {
  const StudentInfo({
    required this.name,
    required this.nim,
    required this.university,
    required this.studyProgram,
  });

  final String name;
  final String nim;
  final String university;
  final String studyProgram;
}

class OrderRecord {
  const OrderRecord({
    required this.number,
    required this.date,
    required this.items,
    required this.paymentMethod,
    required this.total,
    required this.address,
    required this.studentDiscount,
  });

  final String number;
  final DateTime date;
  final List<CartItem> items;
  final String paymentMethod;
  final int total;
  final String address;
  final int studentDiscount;
}

class AppState extends ChangeNotifier {
  final Map<String, CartItem> _cart = {};
  final Set<String> _favorites = {};
  final List<OrderRecord> _orders = [];
  final Map<String, int> _remainingStock = {};

  StudentStatus studentStatus = StudentStatus.notVerified;
  StudentInfo? studentInfo;

  List<CartItem> get cartItems => _cart.values.toList();
  List<Laptop> get favorites => _favorites
      .map((name) => _laptopsByName[name])
      .whereType<Laptop>()
      .toList();
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  static final Map<String, Laptop> _laptopsByName = {};

  void registerLaptops(List<Laptop> laptops) {
    for (final laptop in laptops) {
      _laptopsByName[laptop.name] = laptop;
      _remainingStock.putIfAbsent(laptop.name, () => laptop.stock);
    }
  }

  int remainingStock(Laptop laptop) =>
      _remainingStock[laptop.name] ?? laptop.stock;

  String stockLimitMessage(Laptop laptop) =>
      'Stok ${laptop.name} tersisa ${remainingStock(laptop)} unit. '
      'Jumlah pesanan tidak dapat melebihi stok.';

  bool isFavorite(Laptop laptop) => _favorites.contains(laptop.name);

  void toggleFavorite(Laptop laptop) {
    if (_favorites.contains(laptop.name)) {
      _favorites.remove(laptop.name);
    } else {
      _favorites.add(laptop.name);
    }
    notifyListeners();
  }

  bool addToCart(Laptop laptop) {
    final item = _cart[laptop.name];
    if ((item?.quantity ?? 0) >= remainingStock(laptop)) return false;
    if (item == null) {
      _cart[laptop.name] = CartItem(laptop, 1);
    } else {
      item.quantity++;
    }
    notifyListeners();
    return true;
  }

  bool changeQuantity(Laptop laptop, int delta) {
    final item = _cart[laptop.name];
    if (item == null) return false;
    if (item.quantity + delta > remainingStock(laptop)) return false;
    item.quantity += delta;
    if (item.quantity <= 0) _cart.remove(laptop.name);
    notifyListeners();
    return true;
  }

  void removeFromCart(Laptop laptop) {
    _cart.remove(laptop.name);
    notifyListeners();
  }

  int get cartSubtotal => _cart.values.fold(
    0,
    (total, item) => total + item.laptop.price * item.quantity,
  );

  int get studentDiscount =>
      studentStatus == StudentStatus.verified ? (cartSubtotal * 10 ~/ 100) : 0;

  void submitStudentVerification(StudentInfo info, {bool approve = true}) {
    studentInfo = info;
    studentStatus = StudentStatus.pending;
    notifyListeners();
  }

  void resolveStudentVerification(bool approved) {
    studentStatus = approved ? StudentStatus.verified : StudentStatus.rejected;
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  String? placeOrder(OrderRecord order) {
    final orderedQuantities = <String, int>{};
    final orderedLaptops = <String, Laptop>{};
    for (final item in order.items) {
      orderedQuantities.update(
        item.laptop.name,
        (quantity) => quantity + item.quantity,
        ifAbsent: () => item.quantity,
      );
      orderedLaptops[item.laptop.name] = item.laptop;
    }

    for (final entry in orderedQuantities.entries) {
      final laptop = orderedLaptops[entry.key]!;
      if (entry.value > remainingStock(laptop)) {
        return stockLimitMessage(laptop);
      }
    }

    for (final entry in orderedQuantities.entries) {
      final laptop = orderedLaptops[entry.key]!;
      _remainingStock[entry.key] = remainingStock(laptop) - entry.value;
    }
    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return null;
  }
}
