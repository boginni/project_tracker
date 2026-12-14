import 'package:app_terminal/app_terminal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/channels/agent_chat_channel.dart';
import 'package:project_tracker/src/domain/dto/entities/agent_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/claude_session_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/token_usage_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/claude_session_status_enum.dart';
import 'package:project_tracker/src/domain/repositories/agent_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_controller.dart';
import 'package:project_tracker/src/ui/agents/controllers/agents_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

import '../../terminal/fake_terminal_process.dart';

class _MockAgentRepository extends Mock implements AgentRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockAgentChatChannel extends Mock implements AgentChatChannel {}

AgentEntity _agent({required int pid, int? parentPid}) => AgentEntity(
  session: ClaudeSessionEntity(
    pid: pid,
    parentPid: parentPid,
    sessionId: 's$pid',
    name: 'agent',
    workingDirectory: '/tmp',
    status: ClaudeSessionStatusEnum.idle,
  ),
  usage: TokenUsageEntity.zero,
);

void main() {
  late TerminalDockStore<AgentChatStore> dock;
  late AgentsController controller;

  setUp(() {
    final terminalController = _MockTerminalController();

    dock = TerminalDockStore();
    when(() => terminalController.store).thenReturn(dock);
    controller = AgentsController(
      _MockAgentRepository(),
      store: AgentsStore(),
      terminalController: terminalController,
    );
  });

  test(
    'given a chat opened in the app before its first message when looking up its agent then it is found by its process',
    () {
      final channel = _MockAgentChatChannel();
      when(() => channel.pid).thenReturn(42);
      dock.addTab(
        AgentChatStore(id: 'c1', title: 'Chat')..connection = channel,
      );

      expect(controller.dockIdOf(_agent(pid: 42, parentPid: 7)), 'c1');
      expect(controller.isShownInPanel('c1'), isTrue);
    },
  );

  test(
    'given a terminal of the app when looking up the agent in its shell then the terminal is found',
    () {
      final process = FakeTerminalProcess();
      final session = TerminalSession(id: 't1', title: 'T', process: process);
      dock.addSession(session);

      expect(
        controller.dockIdOf(_agent(pid: 43, parentPid: process.pid)),
        't1',
      );
    },
  );

  test(
    'given an agent the app did not start when looking it up then it is outside the app',
    () {
      dock.addTab(AgentChatStore(id: 'c1', title: 'Still starting'));

      expect(controller.dockIdOf(_agent(pid: 44, parentPid: 7)), isNull);
    },
  );
}
