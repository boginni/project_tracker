import 'dart:async';

import '../../../domain/failures/tracker_failures.dart';
import '../../../domain/repositories/wakatime_repository.dart';
import 'wakatime_sync_store.dart';

class WakaTimeSyncController {
  final WakaTimeRepository repository;
  final WakaTimeSyncStore store;
  final Duration interval;

  const WakaTimeSyncController(
    this.repository, {
    required this.store,
    this.interval = const Duration(minutes: 2),
  });

  void start() {
    store.timer ??= Timer.periodic(interval, (timer) => unawaited(sync()));
    unawaited(sync());
  }

  void stop() {
    store.timer?.cancel();
    store.timer = null;
  }

  Future<void> sync() async {
    if (store.isSyncing) return;

    store.isSyncing = true;

    final result = await repository.syncAgentActivity();

    store.isSyncing = false;

    if (result.isFailure && result.failure is WakaTimeKeyMissingFailure) {
      return;
    }

    if (result.isFailure) {
      if (result.failure is WakaTimeNotInstalledFailure) {
        stop();
      }

      result.failure.throwError();
    }
  }
}
