import '../enums/deviation_severity_enum.dart';

class SyncDeviationEntity {
  final String title;
  final DeviationSeverityEnum severity;
  final String rule;
  final String description;
  final List<String> examples;
  final bool isFixed;

  const SyncDeviationEntity({
    required this.title,
    required this.severity,
    this.rule = '',
    this.description = '',
    this.examples = const [],
    this.isFixed = false,
  });
}
