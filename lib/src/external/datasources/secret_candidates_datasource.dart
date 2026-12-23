import 'dart:io';

import 'package:path/path.dart' as p;

class SecretCandidatesDatasource {
  const SecretCandidatesDatasource({
    this.fileNames = const {
      '.env',
      'firebase_options.dart',
      'google-services.json',
      'GoogleService-Info.plist',
      'key.properties',
      'secrets.json',
      'credentials.json',
    },
    this.extensions = const {
      '.env',
      '.jks',
      '.keystore',
      '.p12',
      '.p8',
      '.pem',
      '.key',
      '.mobileprovision',
    },
    this.nameParts = const [
      'service-account',
      'service_account',
      'client_secret',
      'firebase-adminsdk',
    ],
    this.skippedFolders = const {
      '.git',
      '.dart_tool',
      '.idea',
      '.gradle',
      '.vscode',
      'build',
      'node_modules',
      'Pods',
      'ephemeral',
      'secrets',
    },
  });

  final Set<String> fileNames;
  final Set<String> extensions;
  final List<String> nameParts;
  final Set<String> skippedFolders;

  Future<List<String>> find(String projectPath) async {
    final candidatePaths = <String>[];

    await _collectCandidatesIn(
      Directory(projectPath),
      projectPath,
      candidatePaths,
    );

    return candidatePaths..sort();
  }

  Future<void> _collectCandidatesIn(
    Directory folder,
    String projectPath,
    List<String> candidatePaths,
  ) async {
    await for (final entity in folder.list(followLinks: false)) {
      final name = p.basename(entity.path);

      if (entity case Directory() when skippedFolders.contains(name) == false) {
        await _collectCandidatesIn(entity, projectPath, candidatePaths);
      }

      final isCandidateFile = entity is File && isCandidate(name);

      if (isCandidateFile) {
        candidatePaths.add(p.relative(entity.path, from: projectPath));
      }
    }
  }

  bool isCandidate(String name) {
    final lowerName = name.toLowerCase();

    final isExample = lowerName.contains('example');
    final isSample = lowerName.contains('sample');

    if (isExample || isSample) {
      return false;
    }

    return fileNames.contains(name) ||
        lowerName.startsWith('.env.') ||
        extensions.contains(p.extension(lowerName)) ||
        (lowerName.endsWith('.json') && nameParts.any(lowerName.contains));
  }
}
