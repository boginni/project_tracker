class TranscriptFileRecord {
  const TranscriptFileRecord({
    required this.path,
    required this.size,
    required this.modifiedAt,
  });

  final String path;
  final int size;
  final DateTime modifiedAt;
}
