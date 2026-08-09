import 'package:tal3etna/features/bills/data/models/bill_item_model.dart';
import 'package:tal3etna/shared/data/models/person_model.dart';

class BillModel {
  BillModel({
    required this.id,
    required this.title,
    required this.createdAt,
    this.people = const [],
    this.items = const [],
    this.restaurantId,
    this.groupImagePath = '',
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final List<PersonModel> people;
  final List<BillItemModel> items;
  final String? restaurantId;
  final String groupImagePath;

  double get total => items.fold(0, (sum, item) => sum + item.total);

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'people': people.map((e) => e.toMap()).toList(),
        'items': items.map((e) => e.toMap()).toList(),
        'restaurantId': restaurantId,
        'groupImagePath': groupImagePath,
      };

  factory BillModel.fromMap(Map<dynamic, dynamic> map) {
    return BillModel(
      id: map['id'] as String,
      title: map['title'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      people: (map['people'] as List<dynamic>? ?? [])
          .map((e) => PersonModel.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => BillItemModel.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
      restaurantId: map['restaurantId'] as String?,
      groupImagePath: map['groupImagePath'] as String? ?? '',
    );
  }
}
