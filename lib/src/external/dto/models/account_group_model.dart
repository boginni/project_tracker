import '../../../domain/dto/entities/project_group_entity.dart';

/// A [ProjectGroupEntity] and its `CLAUDE.md` in `users/{uid}/groups`.
///
/// QUIRK: [AccountGroupModel.fromFirestore] reads a missing field as empty.
class AccountGroupModel {
  const AccountGroupModel({
    required this.id,
    required this.name,
    required this.setupId,
    required this.claudeMd,
    this.createdAt,
  });

  factory AccountGroupModel.fromFirestore(Map<String, dynamic> document) {
    final fields = document['fields'] as Map<String, dynamic>? ?? const {};
    final documentPath = document['name'] as String? ?? '';

    String text(String fieldName) {
      final typedValue = fields[fieldName];
      final string = typedValue is Map<String, dynamic>
          ? typedValue['stringValue']
          : null;

      return string is String ? string : '';
    }

    final id = text('id');

    return AccountGroupModel(
      id: id.isEmpty ? documentPath.split('/').last : id,
      name: text('name'),
      setupId: text('setup'),
      claudeMd: text('claudeMd'),
      createdAt: DateTime.tryParse(text('createdAt')),
    );
  }

  final String id;
  final String name;
  final String setupId;
  final String claudeMd;
  final DateTime? createdAt;

  ProjectGroupEntity toEntity({required String directory}) {
    return ProjectGroupEntity(
      id: id,
      name: name.isEmpty ? id : name,
      setupId: setupId,
      directory: directory,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': {'stringValue': id},
      'name': {'stringValue': name},
      'setup': {'stringValue': setupId},
      'claudeMd': {'stringValue': claudeMd},
      'createdAt': {'stringValue': createdAt?.toIso8601String() ?? ''},
    };
  }
}
