import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/wakatime_repository.dart';
import 'package:project_tracker/src/ui/wakatime_sync/controllers/wakatime_sync_controller.dart';
import 'package:project_tracker/src/ui/wakatime_sync/controllers/wakatime_sync_store.dart';

class _MockWakaTime extends Mock implements WakaTimeRepository {}

void main() {
  late _MockWakaTime repository;
  late WakaTimeSyncStore store;
  late WakaTimeSyncController controller;

  setUp(() {
    repository = _MockWakaTime();
    store = WakaTimeSyncStore();
    controller = WakaTimeSyncController(repository, store: store);
  });

  tearDown(() => store.dispose());

  test(
    'given WakaTime is installed '
    'when the sync starts '
    'then the agents time is sent and the timer keeps running',
    () async {
      when(
        repository.syncAgentActivity,
      ).thenAnswer((_) async => const Result.success(null));

      controller.start();
      await pumpEventQueue();

      verify(repository.syncAgentActivity).called(1);
      expect(store.timer?.isActive, isTrue);
    },
  );

  test(
    'given wakatime-cli is missing '
    'when a sync runs '
    'then the timer stops and the failure is thrown',
    () async {
      when(repository.syncAgentActivity).thenAnswer(
        (_) async => Result.failure(
          WakaTimeNotInstalledFailure('/x', StackTrace.current),
        ),
      );
      store.timer = null;
      controller.stop();

      await expectLater(controller.sync(), throwsA(isA<Object>()));
      expect(store.timer, isNull);
      expect(store.isSyncing, isFalse);
    },
  );

  test(
    'given no API key '
    'when the sync starts '
    'then nothing is thrown and the timer keeps running',
    () async {
      when(repository.syncAgentActivity).thenAnswer(
        (_) async =>
            Result.failure(WakaTimeKeyMissingFailure(StackTrace.current)),
      );

      controller.start();
      await pumpEventQueue();

      expect(store.timer?.isActive, isTrue);
      expect(store.isSyncing, isFalse);
    },
  );
}
