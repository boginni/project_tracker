import '../dto/models/transcript_metadata_model.dart';

class AgentRunFormat {
  const AgentRunFormat();

  static const namePrefix = '[agent] ';

  /// Agents started before their session ids were saved are only
  /// recognisable by the fixed openings of the prompts the app sent them.
  static final _legacyPrompt = RegExp(
    '^(Harness fix from proposal '
    '|Harness sync '
    '|Harness version '
    '|Alignment check '
    '|Apply harness version '
    '|Apply the harness change proposal '
    '|Prepare a harness update preview '
    '|Refactor this project from its harness sync report '
    '|Refactor this code to follow the harness rule '
    '|Commit the uncommitted work in this repository. Read git status '
    '|A program started you )',
  );

  bool isAgentRun(
    TranscriptMetadataModel transcript,
    Set<String> agentSessionIds,
  ) =>
      agentSessionIds.contains(transcript.sessionId) ||
      transcript.customTitle.startsWith(namePrefix) ||
      _legacyPrompt.hasMatch(transcript.firstPrompt);

  String nameWithoutPrefix(String name) =>
      name.startsWith(namePrefix) ? name.substring(namePrefix.length) : name;
}
