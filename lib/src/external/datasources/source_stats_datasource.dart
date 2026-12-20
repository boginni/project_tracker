import 'dart:io';

import 'package:path/path.dart' as p;

const _sourceExtensions = {
  '.dart',
  '.kt',
  '.kts',
  '.java',
  '.swift',
  '.m',
  '.ts',
  '.tsx',
  '.js',
  '.jsx',
  '.py',
  '.go',
  '.rs',
  '.c',
  '.cc',
  '.cpp',
  '.h',
  '.hpp',
  '.cs',
};

final _generatedFile = RegExp(
  r'\.(g|freezed|mocks|gr|config|pb|pbenum|pbjson)\.dart$',
);

class SourceStatsDatasource {
  const SourceStatsDatasource();

  Future<int> countSourceLines(String projectPath) async {
    var lines = 0;

    for (final relativePath in await _sourceFiles(projectPath)) {
      final file = File(p.join(projectPath, relativePath));

      if (await file.exists() == false) {
        continue;
      }

      final bytes = await file.readAsBytes();

      for (final byte in bytes) {
        if (byte == 10) {
          lines++;
        }
      }
    }

    return lines;
  }

  Future<List<String>> _sourceFiles(String projectPath) async {
    if (await Directory(projectPath).exists() == false) {
      return [];
    }

    final result = await Process.run(
      'git',
      ['ls-files', '--cached', '--others', '--exclude-standard'],
      workingDirectory: projectPath,
    );
    final files = result.exitCode == 0
        ? '${result.stdout}'.split('\n')
        : [
            for (final entity in (await Directory(
              projectPath,
            ).list(recursive: true, followLinks: false).toList()))
              if (entity is File) p.relative(entity.path, from: projectPath),
          ];

    return [
      for (final path in files)
        if (_sourceExtensions.contains(p.extension(path)) &&
            _generatedFile.hasMatch(path) == false &&
            path.startsWith('build/') == false &&
            path.contains('/.dart_tool/') == false)
          path,
    ];
  }
}
