import '../../../domain/dto/entities/account_project_entity.dart';

/// An [AccountProjectEntity] as a document in `users/{uid}/projects`.
///
/// Read leniently: a missing or unexpected field in
/// [AccountProjectModel.fromFirestore] reads as empty.
class AccountProjectModel {
  const AccountProjectModel({
    required this.name,
    this.remoteUrl,
    this.setupId,
    this.groupId,
    this.savedAt,
  });

  factory AccountProjectModel.fromFirestore(Map<String, dynamic> document) {
    final fields = document['fields'] as Map<String, dynamic>? ?? const {};
    final documentPath = document['name'] as String? ?? '';

    String? text(String fieldName) {
      final typedValue = fields[fieldName];
      final string = typedValue is Map<String, dynamic>
          ? typedValue['stringValue']
          : null;

      return string is String && string.isNotEmpty ? string : null;
    }

    final savedAt = fields['savedAt'];
    final timestamp = savedAt is Map<String, dynamic>
        ? savedAt['timestampValue']
        : null;

    return AccountProjectModel(
      name: text('name') ?? documentPath.split('/').last,
      remoteUrl: text('remoteUrl'),
      setupId: text('setup'),
      groupId: text('group'),
      savedAt: timestamp is String ? DateTime.tryParse(timestamp) : null,
    );
  }

  final String name;
  final String? remoteUrl;
  final String? setupId;
  final String? groupId;
  final DateTime? savedAt;

  Map<String, dynamic> toFirestore() {
    Map<String, dynamic> textOrNull(String? text) =>
        text == null ? {'nullValue': null} : {'stringValue': text};

    return {
      'name': {'stringValue': name},
      'remoteUrl': textOrNull(remoteUrl),
      'setup': textOrNull(setupId),
      'group': textOrNull(groupId),
      'savedAt': {
        'timestampValue': (savedAt ?? DateTime.now()).toUtc().toIso8601String(),
      },
    };
  }

  AccountProjectEntity toEntity({
    String? localPath,
    bool isTracked = false,
  }) => AccountProjectEntity(
    name: name,
    remoteUrl: remoteUrl,
    setupId: setupId,
    groupId: groupId,
    localPath: localPath,
    isTracked: isTracked,
    isSaved: true,
    savedAt: savedAt,
  );
}
