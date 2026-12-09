class RequestSyncRefactorsParamsEntity {
  final String syncId;
  final List<String> projects;

  const RequestSyncRefactorsParamsEntity({
    required this.syncId,
    required this.projects,
  });
}
