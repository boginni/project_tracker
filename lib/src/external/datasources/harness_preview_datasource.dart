import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/enums/preview_status_enum.dart';
import '../dto/models/records/preview_status_record.dart';
import '../formats/json_object_format.dart';

class HarnessPreviewDatasource {
  final String trackerDirectory;

  const HarnessPreviewDatasource(this.trackerDirectory);

  Directory _previewDirectory(String projectName) => Directory(
    p.normalize(p.absolute(p.join(trackerDirectory, 'previews', projectName))),
  );

  String previewDirectory(String projectName) =>
      _previewDirectory(projectName).path;

  String filesDirectory(String projectName) =>
      p.join(_previewDirectory(projectName).path, 'files');

  String statusFilePath(String projectName) =>
      p.join(_previewDirectory(projectName).path, 'preview.json');

  Future<void> startPreview(String projectName) async {
    final directory = _previewDirectory(projectName);

    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }

    await Directory(filesDirectory(projectName)).create(recursive: true);
    await File(statusFilePath(projectName)).writeAsString(
      const JsonObjectFormat().write({
        'status': 'requested',
        'summary': '',
        'updatedAt': DateTime.now().toIso8601String(),
      }),
    );
  }

  Future<PreviewStatusRecord?> status(String projectName) async {
    final file = File(statusFilePath(projectName));

    if (await file.exists() == false) {
      return null;
    }

    final json = const JsonObjectFormat().tryRead(await file.readAsString());

    if (json == null) {
      return const PreviewStatusRecord(status: PreviewStatusEnum.requested);
    }

    return PreviewStatusRecord(
      status: switch (json['status']) {
        'requested' => PreviewStatusEnum.requested,
        'done' => PreviewStatusEnum.done,
        _ => PreviewStatusEnum.failed,
      },
      summary: json['summary'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  Future<Map<String, String>> previewFiles(String projectName) async {
    final directory = Directory(filesDirectory(projectName));

    if (await directory.exists() == false) {
      return {};
    }

    return {
      for (final file
          in (await directory.list(recursive: true).toList()).whereType<File>())
        p.relative(file.path, from: directory.path): file.path,
    };
  }

  Future<void> apply(String projectName, String projectPath) async {
    final files = await previewFiles(projectName);

    for (final previewFile in files.entries) {
      final target = File(p.join(projectPath, previewFile.key));

      await target.parent.create(recursive: true);
      await File(previewFile.value).copy(target.path);
    }
  }

  Future<void> discard(String projectName) async {
    final directory = _previewDirectory(projectName);

    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}
