import '../../../domain/dto/entities/chat_settings_entity.dart';
import '../../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../../domain/repositories/chat_settings_repository.dart';
import 'settings_store.dart';

class SettingsController {
  final ChatSettingsRepository chatSettingsRepository;
  final SettingsStore store;

  const SettingsController(
    this.chatSettingsRepository, {
    required this.store,
  });

  Future<void> init() async {
    if (store.state is SettingsStoreInitialState) {
      store.state = SettingsStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = SettingsStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await chatSettingsRepository.getChatSettings();

    if (result.isFailure) {
      store.state = SettingsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = SettingsStoreState.success(result.success);
  }

  Future<void> setChatPermissionMode(ChatPermissionModeEnum mode) async {
    store.isSaving = true;

    final result = await chatSettingsRepository.saveChatSettings(
      ChatSettingsEntity(permissionMode: mode),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.state = SettingsStoreState.success(result.success);
  }
}
