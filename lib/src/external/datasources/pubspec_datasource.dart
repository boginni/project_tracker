import 'dart:io';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:path/path.dart' as p;

import '../dto/models/pubspec_model.dart';

class PubspecDatasource {
  const PubspecDatasource();

  Future<List<PubspecModel>> readPackages(String projectPath) async {
    final packages = Directory(p.join(projectPath, 'packages'));

    if (await packages.exists() == false) {
      return [];
    }

    final directories =
        (await packages.list().toList())
            .whereType<Directory>()
            .map((d) => d.path)
            .toList()
          ..sort();

    return [
      for (final directory in directories) ?await _readPubspec(directory),
    ];
  }

  Future<PubspecModel?> readRoot(String projectPath) =>
      _readPubspec(projectPath);

  Future<bool> hasApp(String projectPath) async =>
      File(p.join(projectPath, 'lib', 'main.dart')).exists();

  Future<PubspecModel?> _readPubspec(String directory) async {
    final file = File(p.join(directory, 'pubspec.yaml'));

    if (await file.exists() == false) {
      return null;
    }

    final parseResult = _parsePubspec(
      await file.readAsString(),
      directory: p.normalize(directory),
    );

    return parseResult.isFailure ? null : parseResult.success;
  }

  Result<PubspecModel> _parsePubspec(
    String source, {
    required String directory,
  }) {
    try {
      return Result.success(
        PubspecModel.fromYaml(source, directory: directory),
      );
    } on Exception catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
