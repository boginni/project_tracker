import 'dart:io';

import '../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../domain/dto/entities/working_tree_entity.dart';
import '../dto/models/git_diff_model.dart';
import '../dto/models/working_tree_model.dart';

class GitDatasource {
  const GitDatasource();

  Future<WorkingTreeEntity?> workingTree(String projectPath) async {
    if (!Directory(projectPath).existsSync()) {
      return null;
    }

    final result = await Process.run(
      'git',
      ['status', '--porcelain=v1', '--branch'],
      workingDirectory: projectPath,
    );

    if (result.exitCode != 0) {
      return null;
    }

    return WorkingTreeModel.parse(result.stdout as String);
  }

  Future<List<HarnessFileDiffEntity>> diff(String projectPath) async {
    final result = await Process.run(
      'git',
      ['diff', 'HEAD', '--no-color', '--no-ext-diff'],
      workingDirectory: projectPath,
    );

    return result.exitCode == 0
        ? GitDiffModel.parse(result.stdout as String)
        : [];
  }

  Future<List<HarnessFileDiffEntity>> diffFiles(
    String from,
    String to,
  ) async {
    final result = await Process.run('git', [
      'diff',
      '--no-index',
      '--no-color',
      '--no-ext-diff',
      '--',
      from,
      to,
    ]);

    return GitDiffModel.parse(result.stdout as String);
  }

  Future<String> fetch(String projectPath) async {
    final result = await Process.run(
      'git',
      ['fetch', '--all', '--prune'],
      workingDirectory: projectPath,
    );

    if (result.exitCode != 0) {
      throw ProcessException('git', ['fetch'], '${result.stderr}'.trim());
    }

    return '${result.stderr}${result.stdout}'.trim();
  }

  Future<String> commitAll(String projectPath, String message) async {
    final add = await Process.run(
      'git',
      ['add', '--all'],
      workingDirectory: projectPath,
    );

    if (add.exitCode != 0) {
      throw ProcessException('git', ['add'], '${add.stderr}'.trim());
    }

    final commit = await Process.run(
      'git',
      ['commit', '--message', message],
      workingDirectory: projectPath,
    );

    if (commit.exitCode != 0) {
      throw ProcessException(
        'git',
        ['commit'],
        '${commit.stdout}${commit.stderr}'.trim(),
      );
    }

    return '${commit.stdout}'.trim().split('\n').first;
  }
}
