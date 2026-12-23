import 'package:feature_agent/feature_agent.dart';

import '../../domain/dto/entities/project_session_entity.dart';
import '../formats/agent_run_format.dart';
import 'tracker_datasource.dart';

class ProjectSessionsDatasource {
  const ProjectSessionsDatasource(
    this.agent,
    this.trackerDatasource,
    this.chatHistory, {
    this.recentSessions = 8,
  });

  final AgentAdapter agent;
  final TrackerDatasource trackerDatasource;
  final AgentChatHistoryRepository chatHistory;
  final int recentSessions;

  Future<List<ProjectSessionEntity>> sessionsOf(
    String projectName,
    String projectPath,
  ) async {
    final sessions = agent.sessions;

    if (sessions == null) {
      return const [];
    }

    final liveResult = await sessions.liveSessions();

    if (liveResult.isFailure) {
      liveResult.failure.throwError();
    }

    final parentPidBySession = {
      for (final session in liveResult.success)
        session.sessionId: session.parentPid,
    };

    final agentSessionIds = await trackerDatasource.getAgentSessionIds();

    bool isAgentRun(AgentConversationEntity conversation) =>
        const AgentRunFormat().isAgentRun(conversation, agentSessionIds);
    final foundResult = await sessions.conversations(
      projectPath,
      limit: recentSessions,
      countsToLimit: (conversation) => !isAgentRun(conversation),
    );

    if (foundResult.isFailure) {
      foundResult.failure.throwError();
    }

    final foundConversations = foundResult.success;
    final conversations = [
      ...foundConversations.where((c) => !isAgentRun(c)).take(recentSessions),
      ...foundConversations.where(isAgentRun),
    ];
    final defaultNames = {
      '$projectName · ${agent.provider.name}',
      '$projectName · Claude',
    };

    final savedNames = {
      for (final conversation in conversations)
        conversation.sessionId: await _savedNameOf(conversation.sessionId),
    };

    return [
      for (final conversation in conversations)
        ProjectSessionEntity(
          sessionId: conversation.sessionId,
          title: [
            savedNames[conversation.sessionId] ?? '',
            conversation.title,
            if (defaultNames.contains(conversation.name) == false)
              const AgentRunFormat().nameWithoutPrefix(conversation.name),
            conversation.firstPrompt,
          ].firstWhere((title) => title.isNotEmpty, orElse: () => ''),
          name: const AgentRunFormat().nameWithoutPrefix(conversation.name),
          firstPrompt: conversation.firstPrompt,
          lastActivityAt: conversation.lastActivityAt,
          isAgentRun: isAgentRun(conversation),
          isLive: parentPidBySession.containsKey(conversation.sessionId),
          parentPid: parentPidBySession[conversation.sessionId],
          contextTokens: conversation.contextTokens,
        ),
    ];
  }

  Future<String> _savedNameOf(String sessionId) async {
    final recordResult = await chatHistory.recordOf(sessionId);

    if (recordResult.isFailure) {
      recordResult.failure.throwError();
    }

    return recordResult.success?.name ?? '';
  }
}
