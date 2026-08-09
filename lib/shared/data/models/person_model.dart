class PersonModel {
  PersonModel({
    required this.id,
    required this.name,
    this.lastUsedAt,
    this.usageCount = 0,
  });

  final String id;
  final String name;
  final DateTime? lastUsedAt;
  final int usageCount;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'lastUsedAt': lastUsedAt?.millisecondsSinceEpoch,
        'usageCount': usageCount,
      };

  factory PersonModel.fromMap(Map<dynamic, dynamic> map) {
    return PersonModel(
      id: map['id'] as String,
      name: map['name'] as String,
      lastUsedAt: map['lastUsedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastUsedAt'] as int)
          : null,
      usageCount: map['usageCount'] as int? ?? 0,
    );
  }

  PersonModel copyWith({
    String? id,
    String? name,
    DateTime? lastUsedAt,
    int? usageCount,
  }) {
    return PersonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      usageCount: usageCount ?? this.usageCount,
    );
  }
}
