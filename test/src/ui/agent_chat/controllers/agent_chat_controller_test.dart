import 'dart:io';
import 'package:feature_settings/feature_settings.dart';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_controller.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';
import 'package:feature_agent/feature_agent.dart';

class _MockConnection extends Mock implements AgentChatChannel {}

void main() {
  late _MockConnection connection;
  late StreamController<ChatEventEntity> events;
  late AgentChatStore store;
  late AgentChatController controller;
  late Directory folder;
  late AgentChatHistoryRepositoryImpl history;
  late Settings settings;

  setUp(() {
    connection = _MockConnection();
    events = StreamController();
    when(() => connection.events).thenAnswer((_) => events.stream);
    store = AgentChatStore(id: '1', title: 'Chat');
    settings = Settings(
      InMemorySettingsDatasource(),
      plugins: const [ProjectTrackerSettings()],
    );
    folder = Directory.systemTemp.createTempSync('agent_chat_test');
    history = AgentChatHistoryRepositoryImpl(
      AgentChatHistoryDatasource(folder.path),
    );
    controller = AgentChatController(
      settings,
      history,
      const AgentProviderEntity(
        id: 'claude',
        name: 'Claude Code',
        defaultModel: 'm',
      ),
      store: store,
    )..attach(connection);
  });

  tearDown(() => folder.deleteSync(recursive: true));

  test(
    'given typed text when sending then it goes to the agent, shows as a user entry and the chat is busy until the turn ends',
    () async {
      store.inputController.text = '  fix the tests ';

      controller.send();

      verify(() => connection.send('fix the tests')).called(1);
      expect(
        (store.entries.single as UserChatEntryEntity).text,
        'fix the tests',
      );
      expect(store.inputController.text, isEmpty);
      expect(store.isBusy, isTrue);

      events.add(
        const ChatTurnFinishedEventEntity(isError: false, contextTokens: 1200),
      );
      await pumpEventQueue();

      expect(store.isBusy, isFalse);
      expect(store.contextTokens, 1200);
    },
  );

  test('given a closed chat when sending then nothing is sent', () async {
    events.add(const ChatClosedEventEntity(exitCode: 1, errorOutput: 'boom'));
    await pumpEventQueue();
    store.inputController.text = 'hello';

    controller.send();

    verifyNever(() => connection.send(any()));
    expect(store.isClosed, isTrue);
    expect(store.entries.last, isA<ClosedChatEntryEntity>());
  });

  test(
    'given a chat when toggling auto mode then the connection switches and the store shows it',
    () {
      controller.toggleAutoMode();
      expect(store.isAutoMode, isTrue);
      verify(() => connection.setAutoMode(isEnabled: true)).called(1);

      controller.toggleAutoMode();
      expect(store.isAutoMode, isFalse);
      verify(() => connection.setAutoMode(isEnabled: false)).called(1);
    },
  );

  test(
    'given a chat when switching auto mode on and off then each choice is saved for new chats',
    () async {
      controller.toggleAutoMode();
      await pumpEventQueue();
      expect(
        settings.get(ProjectTrackerSettings.chatPermissionMode),
        ChatPermissionModeEnum.auto,
      );

      controller.toggleAutoMode();
      await pumpEventQueue();
      expect(
        settings.get(ProjectTrackerSettings.chatPermissionMode),
        ChatPermissionModeEnum.ask,
      );
      verify(() => connection.setAutoMode(isEnabled: true)).called(1);
      expect(store.isAutoMode, isFalse);
    },
  );

  test(
    'given a chat renamed before the agent gave it a session id '
    'when the session starts '
    'then the name shows at once and is saved in the chat record',
    () async {
      controller.startRenaming();
      store.renameController.text = '  Login screen  ';

      expect(controller.rename(), isTrue);
      expect(store.title, 'Login screen');
      expect(store.isRenaming, isFalse);
      expect((await history.records()).success, isEmpty);

      controller.onEvent(
        const ChatStartedEventEntity(sessionId: 's1', model: 'model-a'),
      );
      await store.historySaving;
      await pumpEventQueue();

      final record = (await history.recordOf('s1')).success;
      expect(record?.name, 'Login screen');
      expect(record?.model, 'model-a');
      expect(record?.providerId, 'claude');
    },
  );

  test(
    'given a turn when it finishes then the message and the answer are saved to the chat history',
    () async {
      events.add(const ChatStartedEventEntity(sessionId: 's1', model: 'm'));
      await pumpEventQueue();
      store.inputController.text = 'fix the tests';
      controller.send();
      events
        ..add(const ChatTextDeltaEventEntity('do'))
        ..add(const ChatBlockEventEntity(ChatTextBlockEntity('done')))
        ..add(const ChatTurnFinishedEventEntity(isError: false));
      await pumpEventQueue();
      await store.historySaving;

      final saved = (await history.events('s1')).success.events;
      expect(
        saved.whereType<ChatUserMessageEventEntity>().single.text,
        'fix the tests',
      );
      expect(saved.whereType<ChatTextDeltaEventEntity>(), isEmpty);
      expect(saved.last, isA<ChatTurnFinishedEventEntity>());
    },
  );

  test(
    'given an empty name when renaming then the chat keeps its title',
    () {
      controller.startRenaming();
      store.renameController.text = '   ';

      expect(controller.rename(), isFalse);
      expect(store.title, 'Chat');
      expect(store.isRenaming, isTrue);
    },
  );
}
