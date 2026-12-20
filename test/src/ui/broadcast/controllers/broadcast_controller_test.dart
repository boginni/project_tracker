import 'package:app_terminal/app_terminal.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/broadcast/controllers/broadcast_controller.dart';
import 'package:project_tracker/src/ui/broadcast/controllers/broadcast_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

const _music = ProjectIdentityEntity(name: 'music_lib', path: '/p/music_lib');
const _app = ProjectIdentityEntity(name: 'app', path: '/p/app');

void main() {
  late _MockProjectRepository repository;
  late _MockTerminalController terminal;
  late TerminalDockStore<AgentChatStore> dock;
  late BroadcastStore store;
  late BroadcastController controller;

  setUpAll(() {
    registerFallbackValue(AgentChatStore(id: '', title: ''));
  });

  setUp(() {
    repository = _MockProjectRepository();
    terminal = _MockTerminalController();
    dock = TerminalDockStore();
    store = BroadcastStore();
    controller = BroadcastController(
      repository,
      store: store,
      terminalController: terminal,
    );

    when(() => terminal.store).thenReturn(dock);
    when(
      () => terminal.openChat(
        title: any(named: 'title'),
        workingDirectory: any(named: 'workingDirectory'),
        prompt: any(named: 'prompt'),
        isShown: any(named: 'isShown'),
        isFromBroadcast: any(named: 'isFromBroadcast'),
        project: any(named: 'project'),
      ),
    ).thenAnswer((_) async {});
    when(
      repository.getProjectIdentities,
    ).thenAnswer((_) async => const Result.success([_music, _app]));
  });

  test(
    'given an open chat when opening the broadcast then the agents show and the projects load',
    () async {
      await controller.open();

      verify(terminal.showAgents).called(1);
      expect(store.isOpen, isTrue);
      expect(
        (store.state as BroadcastStoreSuccessState).projects,
        [_music, _app],
      );
    },
  );

  test(
    'given chats in and out of a project when listing its chats then only the open ones inside it show',
    () {
      final inside = AgentChatStore(
        id: '1',
        title: 'a',
        workingDirectory: '/p/music_lib/packages/x',
      );
      final ended = AgentChatStore(
        id: '2',
        title: 'b',
        workingDirectory: '/p/music_lib',
      )..isClosed = true;
      final outside = AgentChatStore(
        id: '3',
        title: 'c',
        workingDirectory: '/p/music_lib_other',
      );
      dock
        ..addTab(inside)
        ..addTab(ended)
        ..addTab(outside);

      expect(controller.chatsOf(_music), [inside]);
    },
  );

  test(
    'given two selected projects, one aimed at its chat, when sending then that chat gets it and the other a new hidden chat',
    () async {
      final chat = AgentChatStore(
        id: 'c1',
        title: 'music_lib · Chat',
        workingDirectory: '/p/music_lib',
      );
      dock.addTab(chat);
      await controller.open();
      controller
        ..toggleProject(_music.path)
        ..toggleProject(_app.path)
        ..selectTarget(_music.path, 'c1');
      store.messageController.text = ' Does it still compile? ';

      await controller.send(title: 'Broadcast');

      verify(() => terminal.sendTo(chat, 'Does it still compile?')).called(1);
      verify(
        () => terminal.openChat(
          title: 'app · Broadcast',
          workingDirectory: '/p/app',
          prompt: 'Does it still compile?',
          isShown: false,
          isFromBroadcast: true,
          project: _app,
        ),
      ).called(1);
      expect(store.isOpen, isFalse);
      expect(store.messageController.text, isEmpty);
    },
  );

  test(
    'given no project selected when sending then nothing is sent and it stays open',
    () async {
      await controller.open();
      store.messageController.text = 'Hello';

      await controller.send(title: 'Broadcast');

      verifyNever(() => terminal.sendTo(any(), any()));
      expect(store.isOpen, isTrue);
    },
  );
}
