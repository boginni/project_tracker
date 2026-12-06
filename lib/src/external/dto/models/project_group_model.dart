import '../../../domain/dto/entities/project_group_entity.dart';

class ProjectGroupModel extends ProjectGroupEntity {
  const ProjectGroupModel({
    required super.id,
    required super.name,
    required super.setupId,
    required super.directory,
    super.createdAt,
  });

  factory ProjectGroupModel.fromJson(
    Map<String, dynamic> json, {
    required String directory,
    required String fallbackId,
  }) {
    final id = json['id'] as String? ?? fallbackId;

    return ProjectGroupModel(
      id: id,
      name: json['name'] as String? ?? id,
      setupId: json['setup'] as String? ?? '',
      directory: directory,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  factory ProjectGroupModel.fromEntity(ProjectGroupEntity entity) {
    return ProjectGroupModel(
      id: entity.id,
      name: entity.name,
      setupId: entity.setupId,
      directory: entity.directory,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'setup': setupId,
      if (createdAt case final createdAt?)
        'createdAt': createdAt.toIso8601String(),
    };
  }
}
