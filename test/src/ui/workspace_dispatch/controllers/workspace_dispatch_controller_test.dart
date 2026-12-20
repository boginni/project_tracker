import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/agent_brief_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/workspace_agent_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/workspace_role_enum.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/domain/repositories/workspace_repository.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';
import 'package:project_tracker/src/ui/workspace_dispatch/controllers/workspace_dispatch_controller.dart';
import 'package:project_tracker/src/ui/workspace_dispatch/controllers/workspace_dispatch_store.dart';

class _MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

void main() {
  test(
    'given changes arriving while a dispatch runs when it ends then one more dispatch runs, never two at once',
    () async {
      final repository = _MockWorkspaceRepository();
      final terminal = _MockTerminalController();
      final store = WorkspaceDispatchStore();
      final controller = WorkspaceDispatchController(
        repository,
        _MockTrackerWatchRepository(),
        store: store,
        terminalController: terminal,
      );
      final first = Completer<Result<List<WorkspaceAgentEntity>>>();
      var calls = 0;
      var running = 0;
      var mostAtOnce = 0;

      when(repository.startReadyTasks).thenAnswer((_) async {
        calls++;
        running++;
        mostAtOnce = running > mostAtOnce ? running : mostAtOnce;
        final result = calls == 1
            ? await first.future
            : const Result<List<WorkspaceAgentEntity>>.success([]);
        running--;

        return result;
      });
      when(
        () => terminal.openClaude(
          title: any(named: 'title'),
          workingDirectory: any(named: 'workingDirectory'),
          addDirectories: any(named: 'addDirectories'),
          prompt: any(named: 'prompt'),
          sessionId: any(named: 'sessionId'),
        ),
      ).thenAnswer((_) async {});

      final dispatching = controller.dispatch();
      await controller.dispatch();
      await controller.dispatch();
      first.complete(
        const Result.success([
          WorkspaceAgentEntity(
            role: WorkspaceRoleEnum.developer,
            name: 'Lab · server · API',
            brief: AgentBriefEntity(
              workingDirectory: '/p/server',
              prompt: 'Build it',
              sessionId: 's1',
            ),
          ),
        ]),
      );
      await dispatching;

      expect(calls, 2);
      expect(mostAtOnce, 1);
      verify(
        () => terminal.openClaude(
          title: 'Lab · server · API',
          workingDirectory: '/p/server',
          addDirectories: const [],
          prompt: 'Build it',
          sessionId: 's1',
        ),
      ).called(1);
    },
  );
}
