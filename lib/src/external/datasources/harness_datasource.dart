import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_file_entity.dart';
import '../../domain/dto/entities/project_harness_entity.dart';

class HarnessDatasource {
  const HarnessDatasource();

  static const _rootHarnessFiles = [
    'CLAUDE.md',
    'AGENTS.md',
    'analysis_options.yaml',
  ];

  String? resolveProjectFolder(String path) {
    var expanded = path.trim();

    if (expanded == '~' || expanded.startsWith('~/')) {
      final home = Platform.environment['HOME'] ?? '';
      expanded = home + expanded.substring(1);
    }

    final normalized = p.normalize(p.absolute(expanded));

    if (!Directory(normalized).existsSync()) {
      return null;
    }

    return normalized;
  }

  String projectName(String folder) => p.basename(folder);

  Future<void> writeHarnessFile(
    String projectPath,
    String relativePath,
    String content,
  ) async {
    File(p.join(projectPath, relativePath))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  Map<String, String> harnessFilesByRelativePath(String projectPath) {
    if (!Directory(projectPath).existsSync()) {
      return {};
    }

    return {
      for (final file in _listHarnessFiles(projectPath))
        if (p.basename(file.path) != 'settings.local.json')
          p.relative(file.path, from: projectPath): file.path,
    };
  }

  DateTime? modifiedAt(String path) {
    final file = File(path);

    if (!file.existsSync()) {
      return null;
    }

    return file.statSync().modified;
  }

  Future<ProjectHarnessEntity> getHarness(String projectPath) async {
    final root = Directory(projectPath);

    if (!root.existsSync()) {
      return const ProjectHarnessEntity(
        folderExists: false,
        isGitRepository: false,
        files: [],
      );
    }

    final isGitRepository =
        FileSystemEntity.typeSync(
          p.join(projectPath, '.git'),
        ) !=
        FileSystemEntityType.notFound;

    final files = _listHarnessFiles(projectPath);

    final uncommitted = isGitRepository
        ? await _uncommittedPaths(projectPath)
        : <String>{};

    return ProjectHarnessEntity(
      folderExists: true,
      isGitRepository: isGitRepository,
      files: [
        for (final file in files)
          _toEntity(
            projectPath,
            file,
            hasUncommittedChanges: uncommitted.contains(
              p.relative(file.path, from: projectPath),
            ),
          ),
      ],
    );
  }

  Future<String> fingerprint(List<String> projectPaths) async {
    final entries = <String>[];

    for (final projectPath in projectPaths) {
      if (!Directory(projectPath).existsSync()) {
        entries.add('$projectPath:missing');
        continue;
      }

      for (final file in _listHarnessFiles(projectPath)) {
        final stat = file.statSync();
        entries.add('${file.path}:${stat.size}:${stat.modified}');
      }
    }

    entries.sort();

    return entries.join('\n');
  }

  List<File> _listHarnessFiles(String projectPath) {
    final files = <File>[
      for (final name in _rootHarnessFiles) File(p.join(projectPath, name)),
    ].where((file) => file.existsSync()).toList();

    final claudeDirectory = Directory(p.join(projectPath, '.claude'));

    if (claudeDirectory.existsSync()) {
      files.addAll(
        claudeDirectory.listSync(recursive: true).whereType<File>(),
      );
    }

    final packagesDirectory = Directory(p.join(projectPath, 'packages'));

    if (packagesDirectory.existsSync()) {
      for (final package
          in packagesDirectory.listSync().whereType<Directory>()) {
        final claudeMd = File(p.join(package.path, 'CLAUDE.md'));

        if (claudeMd.existsSync()) {
          files.add(claudeMd);
        }
      }
    }

    return files;
  }

  HarnessFileEntity _toEntity(
    String projectPath,
    File file, {
    required bool hasUncommittedChanges,
  }) {
    final stat = file.statSync();

    return HarnessFileEntity(
      relativePath: p.relative(file.path, from: projectPath),
      sizeInBytes: stat.size,
      modifiedAt: stat.modified,
      hasUncommittedChanges: hasUncommittedChanges,
    );
  }

  Future<Set<String>> _uncommittedPaths(String projectPath) async {
    const pathspec = [
      '--',
      ..._rootHarnessFiles,
      '.claude',
      'packages/*/CLAUDE.md',
    ];

    final results = await Future.wait([
      Process.run(
        'git',
        ['diff', '--name-only', '--relative', 'HEAD', ...pathspec],
        workingDirectory: projectPath,
      ),
      Process.run(
        'git',
        ['ls-files', '--others', '--exclude-standard', ...pathspec],
        workingDirectory: projectPath,
      ),
    ]);

    return {
      for (final result in results)
        if (result.exitCode == 0)
          ...(result.stdout as String)
              .split('\n')
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty),
    };
  }
}
