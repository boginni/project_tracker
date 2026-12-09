import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/params/start_agent_terminal_params_entity.dart';
import 'package:project_tracker/src/external/datasources/claude_cli_datasource.dart';

void main() {
  const datasource = ClaudeCliDatasource();

  test(
    'given no prompt and no session when building the command then claude opens its session picker on opus 5.5',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(name: 'music_lib · Claude'),
        ),
        "claude --model claude-opus-5-5 -r --name 'music_lib · Claude'",
      );
    },
  );

  test(
    'given a session to resume when building the command then it resumes that session',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(
            name: 'app',
            resumeSessionId: 's1',
          ),
        ),
        "claude --model claude-opus-5-5 -r 's1' --name 'app'",
      );
    },
  );

  test(
    'given a prompt, extra folders and a session id when building the command then each is passed and quoted, the prompt is kept apart from the folder list, and the agent runs in auto mode',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(
            name: "Bob's task",
            addDirectories: ['/p/a'],
            sessionId: 'id-1',
            prompt: 'fix\n  the   tests',
          ),
        ),
        'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1 '
        r"claude --model claude-opus-5-5 --name 'Bob'\''s task' "
        '--permission-mode auto '
        "--session-id 'id-1' --add-dir '/p/a' -- 'fix the tests'",
      );
    },
  );
}
