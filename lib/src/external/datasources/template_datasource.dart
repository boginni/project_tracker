import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:path/path.dart' as p;

import '../../domain/failures/tracker_failures.dart';

const _skippedDirectories = {
  '.git',
  '.dart_tool',
  '.idea',
  '.gradle',
  'build',
  'ephemeral',
  'Pods',
  'failures',
};

const _skippedFiles = {
  '.env',
  '.flutter-plugins',
  '.flutter-plugins-dependencies',
  'local.properties',
  'Generated.xcconfig',
  'flutter_export_environment.sh',
};

class TemplateDatasource {
  final String projectsDirectory;

  const TemplateDatasource(this.projectsDirectory);

  String projectPath(String name) {
    return p.normalize(p.absolute(p.join(projectsDirectory, name)));
  }

  Future<String> createFromTemplate({
    required String templateDirectory,
    required String name,
    String? extraClaudeMdPath,
  }) async {
    final target = projectPath(name);

    if (await Directory(templateDirectory).exists() == false) {
      throw TemplateNotFoundFailure(templateDirectory, StackTrace.current);
    }

    if (await FileSystemEntity.type(target) != FileSystemEntityType.notFound) {
      throw ProjectFolderAlreadyExistsFailure(target, StackTrace.current);
    }

    await Isolate.run(
      () => _copyTemplate(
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

  static Future<void> _copyTemplate({
    required String templateDirectory,
    required String target,
    required String name,
    required String? extraClaudeMdPath,
  }) async {
    final token = await _packageName(templateDirectory);
    final replacements = {
      token: name,
      _camelCase(token): _camelCase(name),
      _titleCase(token): _titleCase(name),
    };

    await for (final entity in _filesUnder(Directory(templateDirectory))) {
      final relative = p.relative(entity.path, from: templateDirectory);
      final renamed = p.joinAll([
        for (final segment in p.split(relative))
          segment == token ? name : segment,
      ]);
      final destination = File(p.join(target, renamed));

      await destination.parent.create(recursive: true);
      await destination.writeAsBytes(
        _renameInside(await entity.readAsBytes(), replacements),
      );
    }

    final extra = extraClaudeMdPath == null ? null : File(extraClaudeMdPath);

    if (extra != null && await extra.exists()) {
      await File(p.join(target, 'CLAUDE.md')).writeAsString(
        '\n\n${await extra.readAsString()}',
        mode: FileMode.append,
      );
    }
  }

  static Stream<File> _filesUnder(Directory directory) async* {
    await for (final entity in directory.list(followLinks: false)) {
      final name = p.basename(entity.path);

      if (entity is Directory && _skippedDirectories.contains(name) == false) {
        yield* _filesUnder(entity);
      } else if (entity is File &&
          _skippedFiles.contains(name) == false &&
          name.endsWith('.iml') == false) {
        yield entity;
      }
    }
  }

  static List<int> _renameInside(
    List<int> bytes,
    Map<String, String> replacements,
  ) {
    final textResult = _decodeText(bytes);

    if (bytes.contains(0) || textResult.isFailure) {
      return bytes;
    }

    final text = textResult.success;
    var result = text;

    for (final replacement in replacements.entries) {
      result = result.replaceAll(replacement.key, replacement.value);
    }

    return result == text ? bytes : utf8.encode(result);
  }

  static Result<String> _decodeText(List<int> bytes) {
    try {
      return Result.success(utf8.decode(bytes));
    } on FormatException catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<String> _packageName(String templateDirectory) async {
    final pubspec = File(p.join(templateDirectory, 'pubspec.yaml'));

    if (await pubspec.exists()) {
      final match = RegExp(
        r'^name:\s*(\S+)',
        multiLine: true,
      ).firstMatch(await pubspec.readAsString());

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
