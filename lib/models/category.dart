class Category {
  final int? id;
  final String name;

  Category({this.id, required this.name});

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(id: map['id'] as int, name: map['name'] as String);
  }
}
