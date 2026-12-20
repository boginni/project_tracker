import '../../domain/dto/entities/project_session_entity.dart';
import '../dto/models/transcript_metadata_model.dart';
import '../formats/agent_run_format.dart';
import 'claude_datasource.dart';
import 'tracker_datasource.dart';

/// A project's recent Claude conversations, the user's own first, then the
/// agents the app started.
class ProjectSessionsDatasource {
  const ProjectSessionsDatasource(
    this.claudeDatasource,
    this.trackerDatasource, {
    this.recentSessions = 8,
  });

  final ClaudeDatasource claudeDatasource;
  final TrackerDatasource trackerDatasource;
  final int recentSessions;

  Future<List<ProjectSessionEntity>> sessionsOf(
    String projectName,
    String projectPath,
  ) async {
    final parentPidBySession = {
      for (final session in await claudeDatasource.liveSessions())
        session.sessionId: session.parentPid,
    };

    final agentSessionIds = await trackerDatasource.getAgentSessionIds();

    bool isAgentRun(TranscriptMetadataModel transcript) =>
        const AgentRunFormat().isAgentRun(transcript, agentSessionIds);
    final foundTranscripts = await claudeDatasource.projectTranscripts(
      projectPath,
      limit: recentSessions,
      countsToLimit: (transcript) => !isAgentRun(transcript),
    );
    final transcripts = [
      ...foundTranscripts.where((t) => !isAgentRun(t)).take(recentSessions),
      ...foundTranscripts.where(isAgentRun),
    ];

    return [
      for (final transcript in transcripts)
        ProjectSessionEntity(
          sessionId: transcript.sessionId,
          title: [
            transcript.aiTitle,
            if (transcript.customTitle != '$projectName · Claude')
              const AgentRunFormat().nameWithoutPrefix(transcript.customTitle),
            transcript.firstPrompt,
          ].firstWhere((title) => title.isNotEmpty, orElse: () => ''),
          name: const AgentRunFormat().nameWithoutPrefix(
            transcript.customTitle,
          ),
          firstPrompt: transcript.firstPrompt,
          lastActivityAt: transcript.lastActivityAt,
          isAgentRun: isAgentRun(transcript),
          isLive: parentPidBySession.containsKey(transcript.sessionId),
          parentPid: parentPidBySession[transcript.sessionId],
          contextTokens: transcript.contextTokens,
        ),
    ];
  }
}
