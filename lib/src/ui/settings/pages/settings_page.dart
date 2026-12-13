import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/settings/project_tracker_settings.dart';
import '../components/appearance_settings_component.dart';
import '../components/chat_settings_component.dart';
import '../components/settings_failure_component.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.controller,
  });

  final SettingsController controller;

  Settings get settings => controller.settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
      ),
      body: StreamBuilder(
        stream: settings.changes,
        builder: (context, snapshot) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (settings.failure != null) const SettingsFailureComponent(),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller.store,
                  builder: (context, child) {
                    return SettingsAdaptiveView(
                      selectedId: controller.store.selectedSection,
                      onSelect: controller.selectSection,
                      sections: _settingsSections(context),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<SettingsSectionEntity> _settingsSections(BuildContext context) {
    return [
      SettingsSectionEntity(
        id: 'appearance',
        title: context.l10n.appearance,
        icon: Icons.palette_outlined,
        children: [
          AppearanceSettingsComponent(
            themeMode: settings.get(AppearanceSettings.themeMode),
            language: settings.get(AppearanceSettings.language),
            onThemeModeChanged: controller.setThemeMode,
            onLanguageChanged: controller.setLanguage,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'chats',
        title: context.l10n.chats,
        icon: Icons.forum_outlined,
        children: [
          ChatSettingsComponent(
            permissionMode: settings.get(
              ProjectTrackerSettings.chatPermissionMode,
            ),
            onPermissionModeChanged: controller.setChatPermissionMode,
          ),
        ],
      ),
    ];
  }
}
