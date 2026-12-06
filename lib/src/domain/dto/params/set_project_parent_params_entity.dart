class SetProjectParentParamsEntity {
  final String projectName;
  final String? setupId;
  final String? groupId;

  const SetProjectParentParamsEntity({
    required this.projectName,
    this.setupId,
    this.groupId,
  });
}
