import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/device_entity.dart';

class FlutterDatasource {
  const FlutterDatasource();

  Future<List<DeviceEntity>> devices() async {
    final result = await Process.run('flutter', ['devices', '--machine']);

    if (result.exitCode != 0) {
      throw ProcessException('flutter', ['devices'], '${result.stderr}');
    }

    final output = result.stdout as String;
    final start = output.indexOf('[');
    final json = start < 0 ? null : jsonDecode(output.substring(start));

    return [
      if (json is List<dynamic>)
        for (final device in json.whereType<Map<String, dynamic>>())
          DeviceEntity(
            id: device['id'] as String? ?? '',
            name: device['name'] as String? ?? '',
            platform: device['targetPlatform'] as String? ?? '',
          ),
    ];
  }

  Future<bool> isFlutterProject(String projectPath) async {
    final pubspec = File(p.join(projectPath, 'pubspec.yaml'));

    return (await pubspec.exists()) &&
        RegExp(
          r'^\s+sdk:\s*flutter',
          multiLine: true,
        ).hasMatch(await pubspec.readAsString());
  }

  Future<bool> isDartProject(String projectPath) {
    return File(p.join(projectPath, 'pubspec.yaml')).exists();
  }

  Future<bool> hasEnvFile(String projectPath) async {
    return File(p.join(projectPath, '.env')).exists();
  }
}
