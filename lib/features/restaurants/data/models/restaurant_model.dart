import 'package:tal3etna/features/restaurants/data/models/menu_item_model.dart';

class RestaurantModel {
  RestaurantModel({
    required this.id,
    required this.name,
    this.image,
    required this.createdAt,
    required this.updatedAt,
    this.menuItems = const [],
  });

  final String id;
  final String name;
  final String? image;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<MenuItemModel> menuItems;

  int get itemCount => menuItems.length;

  RestaurantModel copyWith({
    String? id,
    String? name,
    String? image,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<MenuItemModel>? menuItems,
  }) {
    return RestaurantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      menuItems: menuItems ?? this.menuItems,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'image': image,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
        'menuItems': menuItems.map((e) => e.toMap()).toList(),
      };

  factory RestaurantModel.fromMap(Map<dynamic, dynamic> map) {
    final items = (map['menuItems'] as List<dynamic>? ?? [])
        .map((e) => MenuItemModel.fromMap(e as Map<dynamic, dynamic>))
        .toList();

    return RestaurantModel(
      id: map['id'] as String,
      name: map['name'] as String,
      image: map['image'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      menuItems: items,
    );
  }
}
