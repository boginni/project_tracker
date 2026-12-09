import 'dart:io';

import 'package:path/path.dart' as p;

import '../dto/models/pubspec_model.dart';

class PubspecDatasource {
  const PubspecDatasource();

  List<PubspecModel> readPackages(String projectPath) {
    final packages = Directory(p.join(projectPath, 'packages'));

    if (!packages.existsSync()) {
      return [];
    }

    final directories =
        packages.listSync().whereType<Directory>().map((d) => d.path).toList()
          ..sort();

    return [
      for (final directory in directories) ?_read(directory),
    ];
  }

  PubspecModel? readRoot(String projectPath) => _read(projectPath);

  bool hasApp(String projectPath) =>
      File(p.join(projectPath, 'lib', 'main.dart')).existsSync();

  PubspecModel? _read(String directory) {
    final file = File(p.join(directory, 'pubspec.yaml'));

    if (!file.existsSync()) {
      return null;
    }

    try {
      return PubspecModel.fromYaml(
        file.readAsStringSync(),
        directory: p.normalize(directory),
      );
    } on Exception {
      return null;
    }
  }
}
