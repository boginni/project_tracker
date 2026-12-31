import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/wakatime_repository.dart';
import 'wakatime_store.dart';

class WakaTimeController {
  final WakaTimeRepository repository;
  final WakaTimeStore store;

  const WakaTimeController(this.repository, {required this.store});

  Future<void> init() async {
    if (store.state is WakaTimeStoreInitialState) {
      store.state = WakaTimeStoreState.loading();
      await refresh();
    }
  }

  Future<void> retry() async {
    store.state = WakaTimeStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    final result = await repository.getToday();

    if (result.isFailure && result.failure is WakaTimeKeyMissingFailure) {
      store.state = WakaTimeStoreState.keyMissing();

      return;
    }

    if (result.isFailure) {
      store.state = WakaTimeStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WakaTimeStoreState.success(result.success);
  }

  /// Saves the typed key and shows today's hours, or that it was refused.
  Future<void> saveKey() async {
    final isValid = store.keyFormKey.currentState?.validate() ?? false;

    if (isValid == false) {
      return;
    }

    store
      ..isSavingKey = true
      ..isKeyRefused = false;

    final result = await repository.saveApiKey(store.keyController.text.trim());

    if (result.isFailure) {
      store.isSavingKey = false;
      result.failure.throwError();
    }

    await refresh();

    store
      ..isSavingKey = false
      ..isKeyRefused = store.state is WakaTimeStoreKeyMissingState;

    if (store.isKeyRefused == false) {
      store.keyController.clear();
    }
  }
}
