import 'package:feature_settings/feature_settings.dart';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/channels/agent_chat_channel.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/chat_permission_mode_enum.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_controller.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/entities/chat_entry_entity.dart';

class _MockConnection extends Mock implements AgentChatChannel {}

void main() {
  late _MockConnection connection;
  late StreamController<ChatEventEntity> events;
  late AgentChatStore store;
  late AgentChatController controller;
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
    controller = AgentChatController(
      settings,
      store: store,
    )..attach(connection);
  });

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
}
