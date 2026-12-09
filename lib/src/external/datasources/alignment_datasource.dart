import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/alignment_result_entity.dart';
import '../../domain/dto/entities/alignment_run_entity.dart';
import '../dto/models/alignment_result_model.dart';
import '../dto/models/alignment_run_model.dart';

class AlignmentDatasource {
  final String trackerDirectory;

  const AlignmentDatasource(this.trackerDirectory);

  String get _alignmentsDirectory =>
      p.normalize(p.absolute(p.join(trackerDirectory, 'alignments')));

  String get procedurePath => p.join(_alignmentsDirectory, 'PROCEDURE.md');

  String resultFilePath(String runId, String principleId) =>
      p.join(_alignmentsDirectory, runId, 'results', '$principleId.json');

  Future<List<AlignmentRunEntity>> getAlignments() async {
    final directory = Directory(_alignmentsDirectory);

    if (!directory.existsSync()) {
      return [];
    }

    final directories = directory.listSync().whereType<Directory>().toList()
      ..sort((a, b) => b.path.compareTo(a.path));

    return [
      for (final run in directories) ?await getAlignment(p.basename(run.path)),
    ];
  }

  Future<AlignmentRunEntity?> getAlignment(String id) async {
    final json = _readJson(p.join(_alignmentsDirectory, id, 'alignment.json'));

    return json == null
        ? null
        : AlignmentRunModel.fromJson(json, fallbackId: id);
  }

  Future<Map<String, AlignmentResultEntity>> getResults(String runId) async {
    final directory = Directory(p.join(_alignmentsDirectory, runId, 'results'));

    if (!directory.existsSync()) {
      return {};
    }

    return {
      for (final file in directory.listSync().whereType<File>())
        if (p.extension(file.path) == '.json')
          if (_readJson(file.path) case final json?)
            p.basenameWithoutExtension(
              file.path,
            ): AlignmentResultModel.fromJson(
              json,
              fallbackPrincipleId: p.basenameWithoutExtension(file.path),
            ),
    };
  }

  Future<void> createAlignment(AlignmentRunEntity run) async {
    _writeJson(
      p.join(_alignmentsDirectory, run.id, 'alignment.json'),
      AlignmentRunModel.toJson(run),
    );

    for (final principleId in run.principleIds) {
      _writeJson(
        resultFilePath(run.id, principleId),
        AlignmentResultModel.requestJson(principleId),
      );
    }
  }

  Future<String?> readProcedure() async {
    final file = File(procedurePath);

    return file.existsSync() ? file.readAsStringSync() : null;
  }

  Map<String, dynamic>? _readJson(String path) {
    final file = File(path);

    if (!file.existsSync()) {
      return null;
    }

    try {
      final json = jsonDecode(file.readAsStringSync());

      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }

  void _writeJson(String path, Map<String, dynamic> json) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
  }
}
