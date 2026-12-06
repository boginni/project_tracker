class CreateProjectParamsEntity {
  final String name;
  final String? setupId;
  final String? groupId;

  const CreateProjectParamsEntity({
    required this.name,
    this.setupId,
    this.groupId,
  });
}
