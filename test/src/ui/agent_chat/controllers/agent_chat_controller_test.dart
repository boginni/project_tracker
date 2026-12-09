import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_event_entity.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_settings_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/chat_permission_mode_enum.dart';
import 'package:project_tracker/src/domain/repositories/agent_chat_repository.dart';
import 'package:project_tracker/src/domain/repositories/chat_settings_repository.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_controller.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/chat_entry.dart';

class _MockConnection extends Mock implements AgentChatConnection {}

class _MockChatSettingsRepository extends Mock
    implements ChatSettingsRepository {}

void main() {
  late _MockConnection connection;
  late StreamController<ChatEventEntity> events;
  late AgentChatStore store;
  late AgentChatController controller;
  late _MockChatSettingsRepository settingsRepository;

  setUpAll(() => registerFallbackValue(const ChatSettingsEntity()));

  setUp(() {
    connection = _MockConnection();
    events = StreamController();
    when(() => connection.events).thenAnswer((_) => events.stream);
    store = AgentChatStore(id: '1', title: 'Chat');
    settingsRepository = _MockChatSettingsRepository();
    when(() => settingsRepository.saveChatSettings(any())).thenAnswer(
      (invocation) async => Result.success(
        invocation.positionalArguments.single as ChatSettingsEntity,
      ),
    );
    controller = AgentChatController(settingsRepository, store: store)
      ..attach(connection);
  });

  test(
    'given typed text when sending then it goes to the agent, shows as a user entry and the chat is busy until the turn ends',
    () async {
      store.inputController.text = '  fix the tests ';

      controller.send();

      verify(() => connection.send('fix the tests')).called(1);
      expect((store.entries.single as UserChatEntry).text, 'fix the tests');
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
    expect(store.entries.last, isA<ClosedChatEntry>());
  });

  test(
    'given a chat when toggling auto mode then the connection switches and the store shows it',
    () {
      controller.toggleAutoMode();
      expect(store.isAutoMode, isTrue);
      verify(() => connection.setAutoMode(enabled: true)).called(1);

      controller.toggleAutoMode();
      expect(store.isAutoMode, isFalse);
      verify(() => connection.setAutoMode(enabled: false)).called(1);
    },
  );

  test(
    'given a chat when switching auto mode on and off then each choice is saved for new chats',
    () async {
      controller.toggleAutoMode();
      controller.toggleAutoMode();
      await Future<void>.delayed(Duration.zero);

      final saved = verify(
        () => settingsRepository.saveChatSettings(captureAny()),
      ).captured.cast<ChatSettingsEntity>();
      expect(saved.map((settings) => settings.permissionMode), [
        ChatPermissionModeEnum.auto,
        ChatPermissionModeEnum.ask,
      ]);
      verify(() => connection.setAutoMode(enabled: true)).called(1);
      expect(store.isAutoMode, isFalse);
    },
  );
}
