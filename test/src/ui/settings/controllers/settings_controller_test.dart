import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_settings_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/chat_permission_mode_enum.dart';
import 'package:project_tracker/src/domain/repositories/chat_settings_repository.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_controller.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_store.dart';

class _MockChatSettingsRepository extends Mock
    implements ChatSettingsRepository {}

void main() {
  late _MockChatSettingsRepository repository;
  late SettingsStore store;
  late SettingsController controller;

  setUpAll(() {
    registerFallbackValue(const ChatSettingsEntity());
  });

  setUp(() {
    repository = _MockChatSettingsRepository();
    store = SettingsStore();
    controller = SettingsController(repository, store: store);
  });

  test(
    'given saved settings when init then the store shows them',
    () async {
      when(() => repository.getChatSettings()).thenAnswer(
        (_) async => const Result.success(
          ChatSettingsEntity(permissionMode: ChatPermissionModeEnum.auto),
        ),
      );

      await controller.init();

      final state = store.state;
      expect(state, isA<SettingsStoreSuccessState>());
      expect(
        (state as SettingsStoreSuccessState).chat.permissionMode,
        ChatPermissionModeEnum.auto,
      );
    },
  );

  test(
    'given a loaded page when the mode changes then it is saved and shown',
    () async {
      when(() => repository.saveChatSettings(any())).thenAnswer(
        (invocation) async => Result.success(
          invocation.positionalArguments.first as ChatSettingsEntity,
        ),
      );

      await controller.setChatPermissionMode(ChatPermissionModeEnum.auto);

      final saved =
          verify(
                () => repository.saveChatSettings(captureAny()),
              ).captured.single
              as ChatSettingsEntity;
      expect(saved.permissionMode, ChatPermissionModeEnum.auto);
      expect(store.isSaving, isFalse);
      expect(
        (store.state as SettingsStoreSuccessState).chat.permissionMode,
        ChatPermissionModeEnum.auto,
      );
    },
  );
}
