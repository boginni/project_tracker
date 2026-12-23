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

    if (result.isFailure) {
      store.state = WakaTimeStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WakaTimeStoreState.success(result.success);
  }
}
