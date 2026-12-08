import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/enums/preview_status_enum.dart';

class HarnessPreviewDatasource {
  final String trackerDirectory;

  const HarnessPreviewDatasource(this.trackerDirectory);

  Directory _directory(String projectName) => Directory(
    p.normalize(p.absolute(p.join(trackerDirectory, 'previews', projectName))),
  );

  String previewDirectory(String projectName) => _directory(projectName).path;

  String filesDirectory(String projectName) =>
      p.join(_directory(projectName).path, 'files');

  String statusFilePath(String projectName) =>
      p.join(_directory(projectName).path, 'preview.json');

  Future<void> startPreview(String projectName) async {
    final directory = _directory(projectName);

    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }

    Directory(filesDirectory(projectName)).createSync(recursive: true);
    File(statusFilePath(projectName)).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'status': 'requested', 'summary': '', 'updatedAt': DateTime.now().toIso8601String()})}\n',
    );
  }

  Future<(PreviewStatusEnum, String, DateTime?)?> status(
    String projectName,
  ) async {
    final file = File(statusFilePath(projectName));

    if (!file.existsSync()) {
      return null;
    }

    try {
      final json = jsonDecode(file.readAsStringSync());

      if (json is! Map<String, dynamic>) {
        return (PreviewStatusEnum.requested, '', null);
      }

      return (
        switch (json['status']) {
          'requested' => PreviewStatusEnum.requested,
          'done' => PreviewStatusEnum.done,
          _ => PreviewStatusEnum.failed,
        },
        json['summary'] as String? ?? '',
        DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
    } on FormatException {
      return (PreviewStatusEnum.requested, '', null);
    }
  }

  Map<String, String> previewFiles(String projectName) {
    final directory = Directory(filesDirectory(projectName));

    if (!directory.existsSync()) {
      return {};
    }

    return {
      for (final file in directory.listSync(recursive: true).whereType<File>())
        p.relative(file.path, from: directory.path): file.path,
    };
  }

  Future<void> apply(String projectName, String projectPath) async {
    for (final MapEntry(key: relative, value: path) in previewFiles(
      projectName,
    ).entries) {
      final target = File(p.join(projectPath, relative));
      target.parent.createSync(recursive: true);
      File(path).copySync(target.path);
    }
  }

  Future<void> discard(String projectName) async {
    final directory = _directory(projectName);

    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  }
}
