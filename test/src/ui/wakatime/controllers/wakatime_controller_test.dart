import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/wakatime_duration_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/wakatime_today_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/wakatime_repository.dart';
import 'package:project_tracker/src/ui/wakatime/controllers/wakatime_controller.dart';
import 'package:project_tracker/src/ui/wakatime/controllers/wakatime_store.dart';

class _MockWakaTime extends Mock implements WakaTimeRepository {}

void main() {
  late _MockWakaTime repository;
  late WakaTimeStore store;
  late WakaTimeController controller;

  setUp(() {
    repository = _MockWakaTime();
    store = WakaTimeStore();
    controller = WakaTimeController(repository, store: store);
    when(
      () => repository.saveApiKey(any()),
    ).thenAnswer((_) async => const Result.success(null));
  });

  tearDown(() => store.dispose());

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Form(key: store.keyFormKey, child: const SizedBox()),
      ),
    );
    store.keyController.text = 'typed';
  }

  testWidgets(
    'given a key WakaTime refuses when saving then it is marked as refused',
    (tester) async {
      when(repository.getToday).thenAnswer(
        (_) async =>
            Result.failure(WakaTimeKeyMissingFailure(StackTrace.current)),
      );
      await pumpForm(tester);

      await controller.saveKey();

      verify(() => repository.saveApiKey('typed')).called(1);
      expect(store.state, isA<WakaTimeStoreKeyMissingState>());
      expect(store.isKeyRefused, isTrue);
      expect(store.keyController.text, 'typed');
    },
  );

  testWidgets(
    'given a good key when saving then today is loaded and the field is cleared',
    (tester) async {
      when(repository.getToday).thenAnswer(
        (_) async => const Result.success(
          WakaTimeTodayEntity(
            total: WakaTimeDurationEntity(
              name: '',
              text: '2 hrs',
              totalSeconds: 7200,
            ),
            categories: [],
            projects: [],
          ),
        ),
      );
      await pumpForm(tester);

      await controller.saveKey();

      expect(store.state, isA<WakaTimeStoreSuccessState>());
      expect(store.isKeyRefused, isFalse);
      expect(store.keyController.text, isEmpty);
    },
  );
}
