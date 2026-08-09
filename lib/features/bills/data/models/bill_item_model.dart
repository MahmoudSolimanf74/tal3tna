class BillItemModel {
  BillItemModel({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.orderedBy = const [],
    this.isShared = false,
  });

  final String id;
  final String name;
  final double price;
  final int quantity;
  final List<String> orderedBy;
  final bool isShared;

  double get total => price * quantity;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
        'orderedBy': orderedBy,
        'isShared': isShared,
      };

  factory BillItemModel.fromMap(Map<dynamic, dynamic> map) {
    return BillItemModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int? ?? 1,
      orderedBy: (map['orderedBy'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      isShared: map['isShared'] as bool? ?? false,
    );
  }
}
