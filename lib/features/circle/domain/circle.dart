class Circle {
  const Circle({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  }) : assert(id != ''), assert(name != '');

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  Circle copyWith({String? name, DateTime? updatedAt}) => Circle(
    id: id,
    name: name ?? this.name,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
