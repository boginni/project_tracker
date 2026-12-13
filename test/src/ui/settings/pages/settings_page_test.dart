import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_controller.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_store.dart';
import 'package:project_tracker/src/ui/settings/pages/settings_page.dart';

class _FailingStorage extends InMemorySettingsDatasource {
  @override
  Future<void> write(Map<String, Object?> changes) async =>
      throw StateError('disk');
}

void main() {
  Future<void> pumpPage(WidgetTester tester, SettingsDatasource storage) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsPage(
          controller: SettingsController(
            Settings(
              storage,
              plugins: const [
                AppearanceSettings(),
                ProjectTrackerSettings(),
              ],
            ),
            store: SettingsStore(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('given the settings page when a theme and auto mode are chosen '
      'then both show at once and are saved shortly after', (tester) async {
    final storage = InMemorySettingsDatasource();
    await pumpPage(tester, storage);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.tap(find.byIcon(Icons.forum_outlined));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byIcon(Icons.bolt));
    await tester.pump();
    await tester.pump();

    expect(
      find.textContaining('start in auto mode and don'),
      findsOneWidget,
    );
    expect(storage.values, isEmpty);

    await tester.pump(const Duration(seconds: 1));

    expect(storage.values, {'themeMode': 'dark', 'chatPermissionMode': 'auto'});
  });

  testWidgets('given a save that fails when a theme is chosen '
      'then the page says so', (tester) async {
    await pumpPage(tester, _FailingStorage());

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load or save the settings'),
      findsOneWidget,
    );
  });
}
