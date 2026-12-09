class LibraryFeatureEntity {
  const LibraryFeatureEntity({
    required this.library,
    required this.name,
    required this.version,
    required this.description,
    required this.directory,
    required this.usedBy,
  });

  final String library;
  final String name;
  final String version;
  final String description;
  final String directory;
  final List<String> usedBy;

  String get key => '$library/$name';
}
