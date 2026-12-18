class ShoppingItem {
  final String id;
  final String name;
  final double quantity;
  final double price;
  final String category;
  final String supermarket;
  final bool purchased;
  final String? imagePath;
  final String createdAt;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    required this.category,
    required this.supermarket,
    this.purchased = false,
    this.imagePath,
    required this.createdAt,
  });

  ShoppingItem copyWith({bool? purchased}) => ShoppingItem(
    id: id,
    name: name,
    quantity: quantity,
    price: price,
    category: category,
    supermarket: supermarket,
    purchased: purchased ?? this.purchased,
    imagePath: imagePath,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'price': price,
    'category': category,
    'supermarket': supermarket,
    'purchased': purchased ? 1 : 0,
    'imagePath': imagePath,
    'createdAt': createdAt,
  };

  factory ShoppingItem.fromMap(Map<String, Object?> map) => ShoppingItem(
    id: map['id'] as String,
    name: map['name'] as String,
    quantity: (map['quantity'] as num).toDouble(),
    price: (map['price'] as num).toDouble(),
    category: map['category'] as String,
    supermarket: map['supermarket'] as String,
    purchased: (map['purchased'] as int) == 1,
    imagePath: map['imagePath'] as String?,
    createdAt: map['createdAt'] as String,
  );
}
