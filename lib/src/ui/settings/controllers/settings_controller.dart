import 'package:feature_settings/feature_settings.dart';

import '../../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../../domain/settings/project_tracker_settings.dart';
import 'settings_store.dart';

class SettingsController {
  final Settings settings;
  final SettingsStore store;

  const SettingsController(this.settings, {required this.store});

  void selectSection(String section) {
    store.selectedSection = section;
  }

  void setThemeMode(ThemeModeEnum themeMode) =>
      settings.set(AppearanceSettings.themeMode, themeMode);

  void setLanguage(String? language) =>
      settings.set(AppearanceSettings.language, language);

  void setChatPermissionMode(ChatPermissionModeEnum mode) =>
      settings.set(ProjectTrackerSettings.chatPermissionMode, mode);
}
