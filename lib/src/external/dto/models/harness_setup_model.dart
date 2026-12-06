import '../../../domain/dto/entities/harness_setup_entity.dart';

class HarnessSetupModel extends HarnessSetupEntity {
  const HarnessSetupModel({
    required super.id,
    required super.name,
    required super.templateDirectory,
    super.createdAt,
  });

  factory HarnessSetupModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
  }) {
    final id = json['id'] as String? ?? fallbackId;

    return HarnessSetupModel(
      id: id,
      name: json['name'] as String? ?? id,
      templateDirectory: json['template'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  factory HarnessSetupModel.fromEntity(HarnessSetupEntity entity) {
    return HarnessSetupModel(
      id: entity.id,
      name: entity.name,
      templateDirectory: entity.templateDirectory,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'template': templateDirectory,
      if (createdAt case final createdAt?)
        'createdAt': createdAt.toIso8601String(),
    };
  }
}
