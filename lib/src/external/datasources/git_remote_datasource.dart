import 'dart:io';

import '../../domain/dto/entities/git_remote_entity.dart';

// TODO: move into feature_git once it manages remotes and clones.
class GitRemoteDatasource {
  const GitRemoteDatasource();

  Future<bool> isCloned(String repositoryPath) {
    return Directory(repositoryPath).exists();
  }

  /// Returns the URL of [repositoryPath]'s `origin`, or of its first remote.
  ///
  /// Null when [repositoryPath] isn't a repository or has no remote.
  Future<String?> remoteUrl(String repositoryPath) async {
    if (await Directory(repositoryPath).exists() == false) {
      return null;
    }

    final result = await Process.run('git', [
      'config',
      '--get-regexp',
      r'^remote\..*\.url$',
    ], workingDirectory: repositoryPath);

    if (result.exitCode != 0) {
      return null;
    }

    final urlByRemote = <String, String>{};

    for (final line in (result.stdout as String).split('\n')) {
      final match = RegExp(r'^remote\.(.+)\.url (.+)$').firstMatch(line.trim());

      if (match != null) {
        urlByRemote[match.group(1)!] = match.group(2)!;
      }
    }

    return urlByRemote['origin'] ?? urlByRemote.values.firstOrNull;
  }

  /// Clones [remoteUrl] into [destinationPath], throwing git's own message
  /// when it fails, also when it would wait for a password in a terminal.
  Future<void> clone(String remoteUrl, String destinationPath) async {
    final result = await Process.run(
      'git',
      [
        'clone',
        remoteUrl,
        destinationPath,
      ],
      environment: const {'GIT_TERMINAL_PROMPT': '0'},
    );

    if (result.exitCode != 0) {
      throw ProcessException(
        'git',
        ['clone', remoteUrl, destinationPath],
        (result.stderr as String).trim(),
        result.exitCode,
      );
    }
  }

  /// Returns every remote of [repositoryPath] with its fetch URL.
  Future<List<GitRemoteEntity>> remotes(String repositoryPath) async {
    final output = await _runGit(repositoryPath, ['remote', '-v']);
    final urlByRemote = <String, String>{};

    for (final line in output.split('\n')) {
      final match = RegExp(r'^(\S+)\s+(\S+)\s+\(fetch\)$').firstMatch(line);

      if (match != null) {
        urlByRemote[match.group(1)!] = match.group(2)!;
      }
    }

    return [
      for (final remote in urlByRemote.entries)
        GitRemoteEntity(name: remote.key, url: remote.value),
    ];
  }

  Future<void> addRemote(String repositoryPath, GitRemoteEntity remote) =>
      _runGit(repositoryPath, ['remote', 'add', remote.name, remote.url]);

  Future<void> renameRemote(
    String repositoryPath,
    String oldName,
    String newName,
  ) => _runGit(repositoryPath, ['remote', 'rename', oldName, newName]);

  Future<void> setRemoteUrl(String repositoryPath, GitRemoteEntity remote) =>
      _runGit(repositoryPath, ['remote', 'set-url', remote.name, remote.url]);

  Future<void> removeRemote(String repositoryPath, String name) =>
      _runGit(repositoryPath, ['remote', 'remove', name]);

  /// Runs git in [repositoryPath], throwing its own message when it fails.
  Future<String> _runGit(String repositoryPath, List<String> arguments) async {
    final result = await Process.run(
      'git',
      arguments,
      workingDirectory: repositoryPath,
    );

    if (result.exitCode != 0) {
      throw ProcessException(
        'git',
        arguments,
        (result.stderr as String).trim(),
        result.exitCode,
      );
    }

    return result.stdout as String;
  }
}
