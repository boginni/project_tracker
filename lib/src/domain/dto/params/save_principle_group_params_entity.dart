class SavePrincipleGroupParamsEntity {
  final String? id;
  final String title;
  final String description;

  const SavePrincipleGroupParamsEntity({
    required this.title,
    required this.description,
    this.id,
  });
}
