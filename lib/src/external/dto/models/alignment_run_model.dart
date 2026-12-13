import '../../../domain/dto/entities/alignment_run_entity.dart';

class AlignmentRunModel extends AlignmentRunEntity {
  const AlignmentRunModel({
    required super.id,
    required super.setupId,
    required super.claudeMdPath,
    required super.principleIds,
    super.createdAt,
    super.version,
    super.sessionId,
  });

  factory AlignmentRunModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
  }) {
    return AlignmentRunModel(
      id: json['id'] as String? ?? fallbackId,
      setupId: json['setup'] as String? ?? '',
      claudeMdPath: json['claudeMd'] as String? ?? '',
      principleIds: [
        if (json['principles'] case final List<dynamic> principles)
          ...principles.whereType<String>(),
      ],
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      version: json['version'] as String?,
      sessionId: json['sessionId'] as String?,
    );
  }

  static Map<String, dynamic> toJson(AlignmentRunEntity run) {
    return {
      'id': run.id,
      'setup': run.setupId,
      'claudeMd': run.claudeMdPath,
      'version': run.version,
      'createdAt': run.createdAt?.toIso8601String(),
      'principles': run.principleIds,
      'sessionId': ?run.sessionId,
    };
  }
}
