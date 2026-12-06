class HarnessFileEntity {
  final String relativePath;
  final int sizeInBytes;
  final DateTime modifiedAt;
  final bool hasUncommittedChanges;

  const HarnessFileEntity({
    required this.relativePath,
    required this.sizeInBytes,
    required this.modifiedAt,
    this.hasUncommittedChanges = false,
  });
}
