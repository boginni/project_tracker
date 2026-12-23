import '../../../domain/dto/entities/run_option_entity.dart';
import '../../../domain/dto/enums/run_option_kind_enum.dart';

/// One of `projects.json`'s `runOptions`; one with only a command, or an unknown kind, is a shell option.
class RunOptionModel extends RunOptionEntity {
  const RunOptionModel({
    required super.name,
    required super.kind,
    super.workingDirectory,
    super.entryPoint,
    super.envFile,
    super.arguments,
    super.command,
    super.members,
  });

  factory RunOptionModel.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String? ?? '';

    return RunOptionModel(
      name: json['name'] as String? ?? '',
      kind:
          RunOptionKindEnum.values
              .where((kind) => kind.name == kindName)
              .firstOrNull ??
          RunOptionKindEnum.shell,
      workingDirectory: json['workingDirectory'] as String? ?? '',
      entryPoint: json['entryPoint'] as String? ?? '',
      envFile: json['envFile'] as String? ?? '',
      arguments: json['arguments'] as String? ?? '',
      command: json['command'] as String? ?? '',
      members: switch (json['members']) {
        final List<dynamic> members => members.whereType<String>().toList(),
        _ => const [],
      },
    );
  }

  factory RunOptionModel.fromEntity(RunOptionEntity entity) {
    return RunOptionModel(
      name: entity.name,
      kind: entity.kind,
      workingDirectory: entity.workingDirectory,
      entryPoint: entity.entryPoint,
      envFile: entity.envFile,
      arguments: entity.arguments,
      command: entity.command,
      members: entity.members,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'kind': kind.name,
      if (workingDirectory.isNotEmpty) 'workingDirectory': workingDirectory,
      if (entryPoint.isNotEmpty) 'entryPoint': entryPoint,
      if (envFile.isNotEmpty) 'envFile': envFile,
      if (arguments.isNotEmpty) 'arguments': arguments,
      if (command.isNotEmpty) 'command': command,
      if (members.isNotEmpty) 'members': members,
    };
  }
}
