import 'sync_target_entity.dart';

class SyncAgentEntity {
  final SyncTargetEntity target;
  final String workingDirectory;
  final List<String> addDirectories;
  final List<String> filesLoadedAtStart;
  final List<String> filesToldToRead;
  final String prompt;

  const SyncAgentEntity({
    required this.target,
    required this.workingDirectory,
    required this.prompt,
    this.addDirectories = const [],
    this.filesLoadedAtStart = const [],
    this.filesToldToRead = const [],
  });
}
