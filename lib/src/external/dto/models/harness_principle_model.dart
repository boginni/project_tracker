import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';

class HarnessPrincipleModel extends HarnessPrincipleEntity {
  const HarnessPrincipleModel({
    required super.id,
    required super.title,
    required super.statement,
    required super.explanation,
    required super.implementation,
    super.exceptions,
    super.status,
    super.createdAt,
    super.groupId,
    super.importance,
  });

  factory HarnessPrincipleModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackId,
  }) {
    final id = json['id'] as String? ?? fallbackId;

    return HarnessPrincipleModel(
      id: id,
      title: json['title'] as String? ?? id,
      statement: json['statement'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      implementation: json['implementation'] as String? ?? '',
      exceptions: json['exceptions'] as String? ?? '',
      status: switch (json['status']) {
        'inactive' => PrincipleStatusEnum.inactive,
        _ => PrincipleStatusEnum.active,
      },
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      groupId: switch (json['group']) {
        final String group when group.isNotEmpty => group,
        _ => null,
      },
      importance: switch (json['importance']) {
        final num importance => importance.round().clamp(0, 100),
        _ => 50,
      },
    );
  }

  static Map<String, dynamic> toJson(HarnessPrincipleEntity principle) {
    return {
      'id': principle.id,
      'title': principle.title,
      'statement': principle.statement,
      'explanation': principle.explanation,
      'implementation': principle.implementation,
      'exceptions': principle.exceptions,
      'status': principle.status.name,
      'group': principle.groupId,
      'importance': principle.importance,
      'createdAt': principle.createdAt?.toIso8601String(),
    };
  }
}
