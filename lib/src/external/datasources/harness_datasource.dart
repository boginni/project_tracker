import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_file_entity.dart';
import '../../domain/dto/entities/project_harness_entity.dart';

const _rootHarnessFiles = [
  'CLAUDE.md',
  'AGENTS.md',
  'analysis_options.yaml',
];

class HarnessDatasource {
  const HarnessDatasource();

  Future<String?> resolveProjectFolder(String path) async {
    var expanded = path.trim();

    if (expanded == '~' || expanded.startsWith('~/')) {
      final home = Platform.environment['HOME'] ?? '';

      expanded = home + expanded.substring(1);
    }

    final normalized = p.normalize(p.absolute(expanded));

    if (await Directory(normalized).exists() == false) {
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
    final file = File(p.join(projectPath, relativePath));

    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  Future<Map<String, String>> harnessFilesByRelativePath(
    String projectPath,
  ) async {
    if (await Directory(projectPath).exists() == false) {
      return {};
    }

    return {
      for (final file in await _listHarnessFiles(projectPath))
        if (p.basename(file.path) != 'settings.local.json')
          p.relative(file.path, from: projectPath): file.path,
    };
  }

  Future<DateTime?> modifiedAt(String path) async {
    final file = File(path);

    if (await file.exists() == false) {
      return null;
    }

    return (await file.stat()).modified;
  }

  Future<ProjectHarnessEntity> getHarness(String projectPath) async {
    final root = Directory(projectPath);

    if (await root.exists() == false) {
      return const ProjectHarnessEntity(
        folderExists: false,
        isGitRepository: false,
        files: [],
      );
    }

    final isGitRepository =
        (await FileSystemEntity.type(
          p.join(projectPath, '.git'),
        )) !=
        FileSystemEntityType.notFound;

    final files = await _listHarnessFiles(projectPath);

    final uncommitted = isGitRepository
        ? await _uncommittedPaths(projectPath)
        : <String>{};

    return ProjectHarnessEntity(
      folderExists: true,
      isGitRepository: isGitRepository,
      files: [
        for (final file in files)
          await _toEntity(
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
      if (await Directory(projectPath).exists() == false) {
        entries.add('$projectPath:missing');
        continue;
      }

      for (final file in await _listHarnessFiles(projectPath)) {
        final stat = await file.stat();

        entries.add('${file.path}:${stat.size}:${stat.modified}');
      }
    }

    entries.sort();

    return entries.join('\n');
  }

  Future<List<File>> _listHarnessFiles(String projectPath) async {
    final files = <File>[
      for (final name in _rootHarnessFiles)
        if (await File(p.join(projectPath, name)).exists())
          File(p.join(projectPath, name)),
    ];

    final claudeDirectory = Directory(p.join(projectPath, '.claude'));

    if (await claudeDirectory.exists()) {
      files.addAll(
        (await claudeDirectory.list(recursive: true).toList())
            .whereType<File>(),
      );
    }

    final packagesDirectory = Directory(p.join(projectPath, 'packages'));

    if (await packagesDirectory.exists()) {
      for (final package
          in (await packagesDirectory.list().toList()).whereType<Directory>()) {
        final claudeMd = File(p.join(package.path, 'CLAUDE.md'));

        if (await claudeMd.exists()) {
          files.add(claudeMd);
        }
      }
    }

    return files;
  }

  Future<HarnessFileEntity> _toEntity(
    String projectPath,
    File file, {
    required bool hasUncommittedChanges,
  }) async {
    final stat = await file.stat();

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
