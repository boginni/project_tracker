import 'package:feature_auth_settings/feature_auth_settings.dart';
import '../../secrets/controllers/secrets_controller.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_agent/feature_agent.dart';

import '../../../domain/settings/project_tracker_settings.dart';
import 'settings_store.dart';
import '../../../domain/dto/entities/app_folders_entity.dart';
import '../../../domain/repositories/app_folders_repository.dart';
import '../../../domain/repositories/app_install_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';

class SettingsController {
  final Settings settings;
  final AppInstallRepository installRepository;
  final AppFoldersRepository foldersRepository;
  final AppFoldersEntity folders;
  final SettingsStore store;
  final AccountSettingsController accountController;
  final TerminalController terminalController;
  final SecretsController secretsController;

  const SettingsController(
    this.settings,
    this.installRepository,
    this.foldersRepository,
    this.folders, {
    required this.store,
    required this.accountController,
    required this.terminalController,
    required this.secretsController,
  });

  /// Builds and installs the app again in a run terminal; the running app keeps going until restarted.
  Future<void> reinstall({required String title}) async {
    final result = await installRepository.getReinstallCommand();

    if (result.isFailure) {
      result.failure.throwError();
    }

    await terminalController.openSession(
      title: title,
      workingDirectory: result.success.workingDirectory,
      initialCommand: result.success.initialCommand,
      isFlutterRun: true,
    );
  }

  void init() {
    accountController.init();
  }

  void selectSection(String section) {
    store.selectedSection = section;
  }

  Future<void> pickTrackerFolder() async {
    final result = await foldersRepository.pickTrackerFolder();

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final folder?) {
      settings.set(ProjectTrackerSettings.trackerFolder, folder);
    }
  }

  Future<void> pickProjectsFolder() async {
    final result = await foldersRepository.pickProjectsFolder();

    if (result.isFailure) {
      result.failure.throwError();
    }

    if (result.success case final folder?) {
      settings.set(ProjectTrackerSettings.projectsFolder, folder);
    }
  }

  void useDefaultFolders() {
    settings
      ..reset(ProjectTrackerSettings.trackerFolder)
      ..reset(ProjectTrackerSettings.projectsFolder);
  }

  void setThemeMode(ThemeModeEnum themeMode) =>
      settings.set(AppearanceSettings.themeMode, themeMode);

  void setLanguage(String? language) =>
      settings.set(AppearanceSettings.language, language);

  void setChatPermissionMode(ChatPermissionModeEnum mode) =>
      settings.set(ProjectTrackerSettings.chatPermissionMode, mode);
}
