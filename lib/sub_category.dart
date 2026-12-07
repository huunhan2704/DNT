class SubCategory {
  final String id;
  final int categoryId;
  final String name;
  final String title;
  final String description;

  SubCategory({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.title,
    required this.description,
  });

  factory SubCategory.fromMap(Map<String, dynamic> map) {
    return SubCategory(
      id: map['id'].toString(),
      categoryId: map['categoryId'] as int,
      name: map['name'].toString(),
      title: map['title'].toString(),
      description: map['description'].toString(),
    );
  }
}
