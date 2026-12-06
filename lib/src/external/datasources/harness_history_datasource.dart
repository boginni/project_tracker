import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_file_diff_entity.dart';
import '../../domain/dto/entities/harness_version_entity.dart';
import '../dto/models/git_diff_model.dart';
import '../dto/models/harness_version_model.dart';

class HarnessHistoryDatasource {
  final String historyDirectory;

  const HarnessHistoryDatasource(this.historyDirectory);

  static const _mirroredFolders = ['setups', 'groups', 'projects'];

  Future<void> ensureRepository() async {
    if (Directory(p.join(historyDirectory, '.git')).existsSync()) {
      return;
    }

    Directory(historyDirectory).createSync(recursive: true);
    await _git(['init', '-q']);
  }

  Future<void> mirror(Map<String, String> sourceByTarget) async {
    for (final folder in _mirroredFolders) {
      final directory = Directory(p.join(historyDirectory, folder));

      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    }

    for (final MapEntry(key: target, value: source) in sourceByTarget.entries) {
      final file = File(source);

      if (!file.existsSync()) {
        continue;
      }

      final destination = File(p.join(historyDirectory, target));
      destination.parent.createSync(recursive: true);
      file.copySync(destination.path);
    }

    await _git(['add', '-A']);
  }

  Future<String?> head() async {
    final result = await _run(['rev-parse', '--verify', '-q', 'HEAD']);

    return result.exitCode == 0 ? (result.stdout as String).trim() : null;
  }

  Future<List<HarnessFileDiffEntity>> pendingChanges() async {
    return GitDiffModel.parse(
      await _git(['diff', '--cached', '--no-color', '--no-renames']),
    );
  }

  Future<String?> commit(String message) async {
    final staged = await _run(['diff', '--cached', '--quiet']);

    if (staged.exitCode == 0 && await head() != null) {
      return null;
    }

    await _git(['commit', '-q', '--allow-empty', '-m', message]);

    return head();
  }

  Future<List<HarnessVersionEntity>> log({int limit = 200}) async {
    if (await head() == null) {
      return [];
    }

    return HarnessVersionModel.parseLog(
      await _git([
        'log',
        '-n',
        '$limit',
        '--format=${HarnessVersionModel.format}',
        '--name-only',
      ]),
    );
  }

  Future<HarnessVersionEntity?> version(String hash) async {
    final result = await _run([
      'log',
      '-1',
      '--format=${HarnessVersionModel.format}',
      '--name-only',
      hash,
      '--',
    ]);

    if (result.exitCode != 0) {
      return null;
    }

    return HarnessVersionModel.parseLog(result.stdout as String).firstOrNull;
  }

  Future<List<HarnessFileDiffEntity>> versionDiff(String hash) async {
    return GitDiffModel.parse(
      await _git(['show', '--no-color', '--no-renames', '--format=', hash]),
    );
  }

  Future<int?> versionsSince(String from, List<String> paths) async {
    final result = await _run([
      'rev-list',
      '--count',
      '$from..HEAD',
      '--',
      ...paths,
    ]);

    if (result.exitCode != 0) {
      return null;
    }

    return int.tryParse((result.stdout as String).trim());
  }

  Future<bool> isAncestor(String ancestor, String descendant) async {
    final result = await _run([
      'merge-base',
      '--is-ancestor',
      ancestor,
      descendant,
    ]);

    return result.exitCode == 0;
  }

  Future<ProcessResult> _run(List<String> arguments) async {
    if (!Directory(historyDirectory).existsSync()) {
      return ProcessResult(0, 128, '', 'no history repository');
    }

    return Process.run(
      'git',
      ['-c', 'core.quotepath=off', ...arguments],
      workingDirectory: historyDirectory,
    );
  }

  Future<String> _git(List<String> arguments) async {
    final result = await _run(arguments);

    if (result.exitCode != 0) {
      throw ProcessException(
        'git',
        arguments,
        '${result.stderr}',
        result.exitCode,
      );
    }

    return result.stdout as String;
  }
}
