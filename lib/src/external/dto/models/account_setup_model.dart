import 'package:path/path.dart' as p;

import '../../../domain/dto/entities/harness_setup_entity.dart';

/// A [HarnessSetupEntity] in `users/{uid}/setups`, its template by project name.
///
/// QUIRK: the template's folder differs per machine, so [templateName] keeps
/// only the project's name and [toEntity] finds it in the projects folder.
class AccountSetupModel {
  const AccountSetupModel({
    required this.id,
    required this.name,
    required this.templateName,
    this.createdAt,
  });

  factory AccountSetupModel.fromEntity(HarnessSetupEntity setup) {
    return AccountSetupModel(
      id: setup.id,
      name: setup.name,
      templateName: p.basename(setup.templateDirectory),
      createdAt: setup.createdAt,
    );
  }

  factory AccountSetupModel.fromFirestore(Map<String, dynamic> document) {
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

    return AccountSetupModel(
      id: id.isEmpty ? documentPath.split('/').last : id,
      name: text('name'),
      templateName: text('template'),
      createdAt: DateTime.tryParse(text('createdAt')),
    );
  }

  final String id;
  final String name;
  final String templateName;
  final DateTime? createdAt;

  HarnessSetupEntity toEntity({required String projectsDirectory}) {
    final template = templateName.isEmpty ? id : templateName;

    return HarnessSetupEntity(
      id: id,
      name: name.isEmpty ? id : name,
      templateDirectory: p.join(projectsDirectory, template),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': {'stringValue': id},
      'name': {'stringValue': name},
      'template': {'stringValue': templateName},
      'createdAt': {'stringValue': createdAt?.toIso8601String() ?? ''},
    };
  }
}
