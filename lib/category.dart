class Category {
  final String id;
  final String name;
  final String title;
  final String description;
  final String icon;

  Category({
    required this.id,
    required this.name,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'].toString(),
      name: map['name'].toString(),
      title: map['title'].toString(),
      description: map['description'].toString(),
      icon: map['icon'].toString(),
    );
  }
}
