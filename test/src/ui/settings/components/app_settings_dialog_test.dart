import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_store.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_controller.dart';
import 'package:project_tracker/src/domain/repositories/secrets_repository.dart';
import 'package:project_tracker/src/domain/dto/entities/app_folders_entity.dart';
import 'package:project_tracker/src/domain/repositories/app_folders_repository.dart';
import 'package:project_tracker/src/domain/repositories/app_install_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_controller.dart';
import 'package:project_tracker/src/ui/settings/controllers/settings_store.dart';
import 'package:project_tracker/src/ui/settings/components/app_settings_dialog.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockInstallRepository extends Mock implements AppInstallRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _FailingStorage extends InMemorySettingsDatasource {
  @override
  Future<void> write(Map<String, Object?> changes) async =>
      throw StateError('disk');
}

class _MockSecretsRepository extends Mock implements SecretsRepository {}

class _MockFoldersRepository extends Mock implements AppFoldersRepository {}

void main() {
  late _MockFoldersRepository foldersRepository;

  setUp(() {
    foldersRepository = _MockFoldersRepository();
  });

  Future<void> pumpDialog(
    WidgetTester tester,
    SettingsDatasource storage,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = SettingsStore();
    final controller = SettingsController(
      Settings(
        storage,
        plugins: const [
          AppearanceSettings(),
          ProjectTrackerSettings(),
        ],
      ),
      _MockInstallRepository(),
      foldersRepository,
      const AppFoldersEntity(
        trackerDirectory: '/repo/tracker',
        projectsDirectory: '/code',
      ),
      store: store,
      accountController: AccountSettingsController(
        createSandboxAuthAdapter(
          InMemoryAuthSessionDatasource(),
          SandboxAuthDatasource(
            SandboxAccountsDatasource(InMemoryAuthSessionDatasource()),
            store: SandboxAuthStore(),
          ),
        ),
        store: store.account,
      ),
      terminalController: _MockTerminalController(),
      secretsController: SecretsController(
        _MockSecretsRepository(),
        Settings(storage, plugins: const [ProjectTrackerSettings()]),
        store: SecretsStore(),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AppSettingsDialog(
                  controller: controller,
                ),
              ),
              child: const Text('open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('given the settings dialog when a theme and auto mode are chosen '
      'then both show at once and are saved shortly after', (tester) async {
    final storage = InMemorySettingsDatasource();
    await pumpDialog(tester, storage);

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
      'then the dialog says so', (tester) async {
    await pumpDialog(tester, _FailingStorage());

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load or save the settings'),
      findsOneWidget,
    );
  });

  testWidgets('given the settings dialog when close is tapped '
      'then it goes away', (tester) async {
    await pumpDialog(tester, InMemorySettingsDatasource());
    expect(find.byType(AppSettingsDialog), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(AppSettingsDialog), findsNothing);
  });

  testWidgets('given the default folders when another tracker is picked '
      'then it is shown, saved and asks for a restart, and can be undone', (
    tester,
  ) async {
    final storage = InMemorySettingsDatasource();
    when(
      foldersRepository.pickTrackerFolder,
    ).thenAnswer((_) async => const Result.success('/other/tracker'));
    await pumpDialog(tester, storage);

    await tester.tap(find.byIcon(Icons.folder_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Default: /repo/tracker'), findsOneWidget);
    expect(find.text('Default: /code'), findsOneWidget);

    await tester.tap(find.text('Tracker folder'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('/other/tracker'), findsOneWidget);
    expect(find.text('Restart the app to use the new folders'), findsOneWidget);
    expect(storage.values, {'trackerFolder': '/other/tracker'});

    await tester.tap(find.text('Use the default folders'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Default: /repo/tracker'), findsOneWidget);
    expect(storage.values, isEmpty);
  });
}
