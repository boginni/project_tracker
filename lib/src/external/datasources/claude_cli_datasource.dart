import '../../domain/dto/params/start_agent_terminal_params_entity.dart';

class ClaudeCliDatasource {
  const ClaudeCliDatasource();

  static const model = 'claude-opus-5-5';

  String terminalCommand(StartAgentTerminalParamsEntity params) {
    final prompt = params.prompt;

    return [
      if (params.addDirectories.isNotEmpty)
        'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1',
      'claude --model $model',
      if (params.resumeSessionId case final sessionId?)
        '-r ${_quote(sessionId)}'
      else if (prompt == null)
        '-r',
      '--name ${_quote(params.name)}',
      if (prompt != null) '--permission-mode auto',
      if (params.sessionId case final sessionId?)
        '--session-id ${_quote(sessionId)}',
      for (final directory in params.addDirectories)
        '--add-dir ${_quote(directory)}',
      if (prompt != null) ...[
        '--',
        _quote(prompt.replaceAll(RegExp(r'\s+'), ' ').trim()),
      ],
    ].join(' ');
  }

  String _quote(String value) => "'${value.replaceAll("'", r"'\''")}'";
}
