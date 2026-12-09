import 'dart:io';

import 'package:path/path.dart' as p;

class SourceStatsDatasource {
  const SourceStatsDatasource();

  static const _extensions = {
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

  static final _generated = RegExp(
    r'\.(g|freezed|mocks|gr|config|pb|pbenum|pbjson)\.dart$',
  );

  Future<int> countSourceLines(String projectPath) async {
    var lines = 0;

    for (final relativePath in await _sourceFiles(projectPath)) {
      final file = File(p.join(projectPath, relativePath));

      if (!file.existsSync()) {
        continue;
      }

      final bytes = file.readAsBytesSync();

      for (final byte in bytes) {
        if (byte == 10) {
          lines++;
        }
      }
    }

    return lines;
  }

  Future<List<String>> _sourceFiles(String projectPath) async {
    if (!Directory(projectPath).existsSync()) {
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
            for (final entity in Directory(
              projectPath,
            ).listSync(recursive: true, followLinks: false))
              if (entity is File) p.relative(entity.path, from: projectPath),
          ];

    return [
      for (final path in files)
        if (_extensions.contains(p.extension(path)) &&
            !_generated.hasMatch(path) &&
            !path.startsWith('build/') &&
            !path.contains('/.dart_tool/'))
          path,
    ];
  }
}
