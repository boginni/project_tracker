class HarnessSetupEntity {
  final String id;
  final String name;
  final String templateDirectory;
  final DateTime? createdAt;

  const HarnessSetupEntity({
    required this.id,
    required this.name,
    required this.templateDirectory,
    this.createdAt,
  });

  String get claudeMdPath => '$templateDirectory/CLAUDE.md';

  int compareByAge(HarnessSetupEntity otherSetup) {
    final byDate = (createdAt ?? DateTime(9999)).compareTo(
      otherSetup.createdAt ?? DateTime(9999),
    );

    return byDate != 0 ? byDate : id.compareTo(otherSetup.id);
  }
}
