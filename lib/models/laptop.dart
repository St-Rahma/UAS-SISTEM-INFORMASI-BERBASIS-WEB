class Laptop {
  const Laptop({
    required this.brand,
    required this.name,
    required this.description,
    required this.processor,
    required this.ram,
    required this.storage,
    required this.screen,
    required this.condition,
    required this.price,
    required this.imageUrl,
    required this.completeness,
    required this.warranty,
    this.battery = '4-5 jam',
    this.physicalCondition = 'Terawat',
    this.available = true,
    this.badge,
    this.stock = 1,
  });

  final String brand;
  final String name;
  final String description;
  final String processor;
  final String ram;
  final String storage;
  final String screen;
  final String condition;
  final int price;
  final String imageUrl;
  final String completeness;
  final String warranty;
  final String battery;
  final String physicalCondition;
  final bool available;
  final String? badge;
  final int stock;
}
