import 'package:app_terminal/app_terminal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_session_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_activity_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/repositories/project_activity_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/project_detail/controllers/project_activity_controller.dart';
import 'package:project_tracker/src/ui/project_detail/controllers/project_activity_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

import '../../terminal/fake_terminal_process.dart';

class _MockRepository extends Mock implements ProjectActivityRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

void main() {
  late _MockTerminalController terminalController;
  late TerminalDockStore<AgentChatStore> terminalStore;
  late ProjectActivityStore store;
  late ProjectActivityController controller;

  const project = TrackedProjectEntity(name: 'app', path: '/p/app');
  const inApp = ProjectSessionEntity(
    sessionId: 's-app',
    title: 'Tuner',
    isLive: true,
    parentPid: 4242,
  );
  const elsewhere = ProjectSessionEntity(
    sessionId: 's-other',
    title: 'Docs',
    isLive: true,
    parentPid: 1,
  );
  const ended = ProjectSessionEntity(sessionId: 's-old', title: 'Old');

  setUp(() {
    terminalController = _MockTerminalController();
    terminalStore = TerminalDockStore();
    terminalStore.addSession(
      TerminalSession(
        id: 't1',
        title: 'app · Claude',
        process: FakeTerminalProcess(),
      ),
    );
    when(() => terminalController.store).thenReturn(terminalStore);
    when(
      () => terminalController.openChat(
        title: any(named: 'title'),
        workingDirectory: any(named: 'workingDirectory'),
        resumeSessionId: any(named: 'resumeSessionId'),
      ),
    ).thenAnswer((_) async {});
    store = ProjectActivityStore();
    controller = ProjectActivityController(
      _MockRepository(),
      name: 'app',
      store: store,
      terminalController: terminalController,
    );
    store.state = ProjectActivityStoreState.success(
      const ProjectActivityEntity(
        project: project,
        sessions: [inApp, elsewhere, ended],
      ),
    );
  });

  test(
    'given live sessions when checking the app terminals then only the one run by an app terminal can be shown',
    () {
      expect(controller.sessionsShownInApp([inApp, elsewhere, ended]), {
        's-app',
      });
    },
  );

  test('given an app session when showing it then its terminal is shown', () {
    controller.showSession(inApp);

    verify(() => terminalController.showSession('t1')).called(1);
  });

  test(
    'given an ended session when resuming then it resumes as a chat in the project',
    () async {
      await controller.resumeSession(ended);

      verify(
        () => terminalController.openChat(
          title: 'app · Old',
          workingDirectory: '/p/app',
          resumeSessionId: 's-old',
        ),
      ).called(1);
    },
  );
}
