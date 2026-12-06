class HarnessVersionEntity {
  final String hash;
  final String message;
  final DateTime date;
  final List<String> paths;

  const HarnessVersionEntity({
    required this.hash,
    required this.message,
    required this.date,
    required this.paths,
  });

  String get shortHash => hash.length > 7 ? hash.substring(0, 7) : hash;

  Set<String> get layers => {
    for (final path in paths)
      if (path.split('/') case [final kind, final id, ...]) '$kind/$id',
  };
}
