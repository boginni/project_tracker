import '../enums/agent_session_status_enum.dart';
import 'sync_target_entity.dart';

class SyncAgentEntity {
  final SyncTargetEntity target;
  final String workingDirectory;
  final List<String> addDirectories;
  final List<String> filesLoadedAtStart;
  final List<String> filesToldToRead;
  final String prompt;
  final AgentSessionStatusEnum? sessionStatus;

  String? get sessionId => target.sessionId;

  const SyncAgentEntity({
    required this.target,
    required this.workingDirectory,
    required this.prompt,
    this.addDirectories = const [],
    this.filesLoadedAtStart = const [],
    this.filesToldToRead = const [],
    this.sessionStatus,
  });
}
