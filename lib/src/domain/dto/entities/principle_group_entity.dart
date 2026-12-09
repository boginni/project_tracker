class PrincipleGroupEntity {
  final String id;
  final String title;
  final String description;

  const PrincipleGroupEntity({
    required this.id,
    required this.title,
    this.description = '',
  });

  @override
  bool operator ==(Object other) =>
      other is PrincipleGroupEntity &&
      other.id == id &&
      other.title == title &&
      other.description == description;

  @override
  int get hashCode => Object.hash(id, title, description);
}
