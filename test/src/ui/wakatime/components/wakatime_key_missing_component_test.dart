import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/wakatime_repository.dart';
import 'package:project_tracker/src/ui/wakatime/controllers/wakatime_controller.dart';
import 'package:project_tracker/src/ui/wakatime/controllers/wakatime_store.dart';
import 'package:project_tracker/src/ui/wakatime/pages/wakatime_page.dart';

class _MockWakaTime extends Mock implements WakaTimeRepository {}

void main() {
  late _MockWakaTime repository;
  late WakaTimeStore store;

  setUp(() {
    repository = _MockWakaTime();
    store = WakaTimeStore();
    when(repository.getToday).thenAnswer(
      (_) async =>
          Result.failure(WakaTimeKeyMissingFailure(StackTrace.current)),
    );
  });

  tearDown(() => store.dispose());

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WakaTimePage(
          controller: WakaTimeController(repository, store: store),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'given no API key when the page opens then it says how to add one',
    (tester) async {
      await pumpPage(tester);

      expect(find.text('Add your WakaTime API key'), findsOneWidget);
      expect(find.textContaining('wakatime.com/settings'), findsOneWidget);
    },
  );

  testWidgets(
    'given something that is not a key when saving then nothing is saved',
    (tester) async {
      await pumpPage(tester);
      await tester.enterText(find.byType(TextFormField), 'hello');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('This is not a WakaTime key'), findsOneWidget);
      verifyNever(() => repository.saveApiKey(any()));
    },
  );
}
