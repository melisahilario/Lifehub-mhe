class Category {
  Category({this.id, required this.name, required this.color});
  final int? id;
  final String name;
  final int color;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'color': color,
  };

  factory Category.fromMap(Map<String, Object?> m) => Category(
    id: (m['id'] as num?)?.toInt(),
    name: m['name'] as String,
    color: (m['color'] as num).toInt(),
  );
}
