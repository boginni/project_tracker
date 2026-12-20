import 'dart:io';

import 'package:feature_git/feature_git.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_version_entity.dart';
import '../formats/harness_version_format.dart';

const _mirroredFolders = ['setups', 'groups', 'projects'];

class HarnessHistoryDatasource {
  final String historyDirectory;

  const HarnessHistoryDatasource(this.historyDirectory);

  Future<void> ensureRepository() async {
    if (await Directory(p.join(historyDirectory, '.git')).exists()) {
      return;
    }

    await Directory(historyDirectory).create(recursive: true);
    await _runGit(['init', '-q']);
  }

  Future<void> mirror(Map<String, String> sourceByTarget) async {
    for (final folder in _mirroredFolders) {
      final directory = Directory(p.join(historyDirectory, folder));

      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    }

    for (final mirrored in sourceByTarget.entries) {
      final target = mirrored.key;
      final file = File(mirrored.value);

      if (await file.exists() == false) {
        continue;
      }

      final destination = File(p.join(historyDirectory, target));

      await destination.parent.create(recursive: true);
      await file.copy(destination.path);
    }

    await _runGit(['add', '-A']);
  }

  Future<String?> head() async {
    final result = await _tryGit(['rev-parse', '--verify', '-q', 'HEAD']);

    return result.exitCode == 0 ? (result.stdout as String).trim() : null;
  }

  Future<List<FileDiffEntity>> pendingChanges() async {
    return const GitDiffFormat().parse(
      await _runGit(['diff', '--cached', '--no-color', '--no-renames']),
    );
  }

  Future<String?> commit(String message) async {
    final staged = await _tryGit(['diff', '--cached', '--quiet']);

    if (staged.exitCode == 0 && await head() != null) {
      return null;
    }

    await _runGit(['commit', '-q', '--allow-empty', '-m', message]);

    return head();
  }

  Future<List<HarnessVersionEntity>> log({int limit = 200}) async {
    if (await head() == null) {
      return [];
    }

    return const HarnessVersionFormat().parseLog(
      await _runGit([
        'log',
        '-n',
        '$limit',
        '--format=${HarnessVersionFormat.format}',
        '--name-only',
      ]),
    );
  }

  Future<HarnessVersionEntity?> version(String hash) async {
    final result = await _tryGit([
      'log',
      '-1',
      '--format=${HarnessVersionFormat.format}',
      '--name-only',
      hash,
      '--',
    ]);

    if (result.exitCode != 0) {
      return null;
    }

    return const HarnessVersionFormat()
        .parseLog(result.stdout as String)
        .firstOrNull;
  }

  Future<List<FileDiffEntity>> versionDiff(String hash) async {
    return const GitDiffFormat().parse(
      await _runGit(['show', '--no-color', '--no-renames', '--format=', hash]),
    );
  }

  Future<int?> versionsSince(String oldVersion, List<String> paths) async {
    final result = await _tryGit([
      'rev-list',
      '--count',
      '$oldVersion..HEAD',
      '--',
      ...paths,
    ]);

    if (result.exitCode != 0) {
      return null;
    }

    return int.tryParse((result.stdout as String).trim());
  }

  Future<bool> isAncestor(String ancestor, String descendant) async {
    final result = await _tryGit([
      'merge-base',
      '--is-ancestor',
      ancestor,
      descendant,
    ]);

    return result.exitCode == 0;
  }

  Future<ProcessResult> _tryGit(List<String> arguments) async {
    if (await Directory(historyDirectory).exists() == false) {
      return ProcessResult(0, 128, '', 'no history repository');
    }

    return Process.run(
      'git',
      ['-c', 'core.quotepath=off', ...arguments],
      workingDirectory: historyDirectory,
    );
  }

  Future<String> _runGit(List<String> arguments) async {
    final result = await _tryGit(arguments);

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
