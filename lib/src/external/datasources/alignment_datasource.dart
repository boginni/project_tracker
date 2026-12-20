import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/alignment_result_entity.dart';
import '../../domain/dto/entities/alignment_run_entity.dart';
import '../dto/models/alignment_result_model.dart';
import '../dto/models/alignment_run_model.dart';
import '../formats/json_object_format.dart';

class AlignmentDatasource {
  final String trackerDirectory;

  const AlignmentDatasource(this.trackerDirectory);

  String get _alignmentsDirectory =>
      p.normalize(p.absolute(p.join(trackerDirectory, 'alignments')));

  String get procedurePath => p.join(_alignmentsDirectory, 'PROCEDURE.md');

  String runFilePath(String runId) =>
      p.join(_alignmentsDirectory, runId, 'alignment.json');

  String resultsDirectory(String runId) =>
      p.join(_alignmentsDirectory, runId, 'results');

  String resultFilePath(String runId, String principleId) =>
      p.join(resultsDirectory(runId), '$principleId.json');

  Future<List<AlignmentRunEntity>> getAlignments() async {
    final directory = Directory(_alignmentsDirectory);

    if (await directory.exists() == false) {
      return [];
    }

    final directories =
        (await directory.list().toList()).whereType<Directory>().toList()
          ..sort((a, b) => b.path.compareTo(a.path));

    return [
      for (final run in directories) ?await getAlignment(p.basename(run.path)),
    ];
  }

  Future<AlignmentRunEntity?> getAlignment(String id) async {
    final json = await _readJson(
      runFilePath(id),
    );

    return json == null
        ? null
        : AlignmentRunModel.fromJson(json, fallbackId: id);
  }

  Future<Map<String, AlignmentResultEntity>> getResults(String runId) async {
    final directory = Directory(resultsDirectory(runId));

    if (await directory.exists() == false) {
      return {};
    }

    return {
      for (final file in (await directory.list().toList()).whereType<File>())
        if (p.extension(file.path) == '.json')
          if (await _readJson(file.path) case final json?)
            p.basenameWithoutExtension(
              file.path,
            ): AlignmentResultModel.fromJson(
              json,
              fallbackPrincipleId: p.basenameWithoutExtension(file.path),
            ),
    };
  }

  Future<void> createAlignment(AlignmentRunEntity run) async {
    await _writeJson(
      runFilePath(run.id),
      AlignmentRunModel.toJson(run),
    );

    for (final principleId in run.principleIds) {
      await _writeJson(
        resultFilePath(run.id, principleId),
        AlignmentResultModel.requestJson(principleId),
      );
    }
  }

  Future<String?> readProcedure() async {
    final file = File(procedurePath);

    return (await file.exists()) ? (await file.readAsString()) : null;
  }

  Future<Map<String, dynamic>?> _readJson(String path) async {
    final file = File(path);

    if (await file.exists() == false) {
      return null;
    }

    return const JsonObjectFormat().tryRead(await file.readAsString());
  }

  Future<void> _writeJson(String path, Map<String, dynamic> json) async {
    final file = File(path);

    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonObjectFormat().write(json));
  }
}
