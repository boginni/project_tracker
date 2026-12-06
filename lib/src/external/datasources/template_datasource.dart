import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../domain/failures/tracker_failures.dart';

class TemplateDatasource {
  final String projectsDirectory;

  const TemplateDatasource(this.projectsDirectory);

  static const _skippedDirectories = {
    '.git',
    '.dart_tool',
    '.idea',
    '.gradle',
    'build',
    'ephemeral',
    'Pods',
    'failures',
  };

  static const _skippedFiles = {
    '.env',
    '.flutter-plugins',
    '.flutter-plugins-dependencies',
    'local.properties',
    'Generated.xcconfig',
    'flutter_export_environment.sh',
  };

  String projectPath(String name) {
    return p.normalize(p.absolute(p.join(projectsDirectory, name)));
  }

  Future<String> createFromTemplate({
    required String templateDirectory,
    required String name,
    String? extraClaudeMdPath,
  }) async {
    final target = projectPath(name);

    if (!Directory(templateDirectory).existsSync()) {
      throw TemplateNotFoundFailure(templateDirectory, StackTrace.current);
    }

    if (FileSystemEntity.typeSync(target) != FileSystemEntityType.notFound) {
      throw ProjectFolderAlreadyExistsFailure(target, StackTrace.current);
    }

    await Isolate.run(
      () => _copy(
        templateDirectory: templateDirectory,
        target: target,
        name: name,
        extraClaudeMdPath: extraClaudeMdPath,
      ),
    );

    final init = await Process.run('git', ['init'], workingDirectory: target);

    if (init.exitCode != 0) {
      throw ProcessException('git', ['init'], '${init.stderr}', init.exitCode);
    }

    return target;
  }

  static void _copy({
    required String templateDirectory,
    required String target,
    required String name,
    required String? extraClaudeMdPath,
  }) {
    final token = _packageName(templateDirectory);
    final replacements = {
      token: name,
      _camelCase(token): _camelCase(name),
      _titleCase(token): _titleCase(name),
    };

    for (final entity in _walk(Directory(templateDirectory))) {
      final relative = p.relative(entity.path, from: templateDirectory);
      final renamed = p.joinAll([
        for (final segment in p.split(relative))
          segment == token ? name : segment,
      ]);
      final destination = File(p.join(target, renamed));

      destination.parent.createSync(recursive: true);
      destination.writeAsBytesSync(
        _rename(entity.readAsBytesSync(), replacements),
      );
    }

    final extra = extraClaudeMdPath == null ? null : File(extraClaudeMdPath);

    if (extra != null && extra.existsSync()) {
      File(p.join(target, 'CLAUDE.md')).writeAsStringSync(
        '\n\n${extra.readAsStringSync()}',
        mode: FileMode.append,
      );
    }
  }

  static Iterable<File> _walk(Directory directory) sync* {
    for (final entity in directory.listSync(followLinks: false)) {
      final name = p.basename(entity.path);

      if (entity is Directory && !_skippedDirectories.contains(name)) {
        yield* _walk(entity);
      } else if (entity is File &&
          !_skippedFiles.contains(name) &&
          !name.endsWith('.iml')) {
        yield entity;
      }
    }
  }

  static List<int> _rename(List<int> bytes, Map<String, String> replacements) {
    if (bytes.contains(0)) {
      return bytes;
    }

    final String text;

    try {
      text = utf8.decode(bytes);
    } on FormatException {
      return bytes;
    }

    var result = text;

    for (final entry in replacements.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }

    return result == text ? bytes : utf8.encode(result);
  }

  static String _packageName(String templateDirectory) {
    final pubspec = File(p.join(templateDirectory, 'pubspec.yaml'));

    if (pubspec.existsSync()) {
      final match = RegExp(
        r'^name:\s*(\S+)',
        multiLine: true,
      ).firstMatch(pubspec.readAsStringSync());

      if (match != null) {
        return match.group(1)!;
      }
    }

    return p.basename(templateDirectory);
  }

  static String _camelCase(String snake) {
    final parts = snake.split('_');

    return parts.first +
        parts.skip(1).map((part) {
          return part.isEmpty ? '' : part[0].toUpperCase() + part.substring(1);
        }).join();
  }

  static String _titleCase(String snake) {
    return snake
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}
