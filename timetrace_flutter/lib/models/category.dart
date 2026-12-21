
class Category {
  final int categoryId;
  final String name;

  Category({
    required this.categoryId,
    required this.name,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      categoryId: map['_id'] as int,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      '_id': categoryId,
      'name': name,
    };
  }
}
