import 'package:app_l10n/app_l10n.dart';
import 'secrets_settings_component.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/settings/project_tracker_settings.dart';
import '../../auth/app_account_settings_texts.dart';
import '../../auth/app_auth_settings.dart';
import '../../mcp/mcp_route.dart';
import '../controllers/settings_controller.dart';
import 'appearance_settings_component.dart';
import 'chat_settings_component.dart';
import 'folders_settings_component.dart';
import 'settings_failure_component.dart';

class AppSettingsDialog extends StatelessWidget {
  const AppSettingsDialog({
    super.key,
    required this.controller,
  });

  final SettingsController controller;

  Settings get settings => controller.settings;

  @override
  Widget build(BuildContext context) {
    return SettingsDialog(
      title: context.l10n.settings,
      closeLabel: context.l10n.close,
      onClose: () => Navigator.of(context).pop(),
      child: StreamBuilder(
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
      SettingsSectionEntity(
        id: 'folders',
        title: context.l10n.folders,
        icon: Icons.folder_outlined,
        children: [
          FoldersSettingsComponent(
            folders: controller.folders,
            trackerFolder: settings.get(ProjectTrackerSettings.trackerFolder),
            projectsFolder: settings.get(ProjectTrackerSettings.projectsFolder),
            onPickTracker: controller.pickTrackerFolder,
            onPickProjects: controller.pickProjectsFolder,
            onUseDefaults: controller.useDefaultFolders,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'secrets',
        title: context.l10n.secrets,
        icon: Icons.key_outlined,
        children: [
          SecretsSettingsComponent(
            keyPath: settings.get(ProjectTrackerSettings.secretsKeyPath),
            onPickKey: controller.secretsController.pickKey,
            onCreateKey: controller.secretsController.createKey,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'agents',
        title: context.l10n.agents_mcp,
        icon: Icons.smart_toy_outlined,
        children: [
          SettingsGroupComponent(
            children: [
              ActionSettingTile(
                title: context.l10n.agents_mcp,
                subtitle: context.l10n.what_the_mcp_server_tells_agents_message,
                icon: Icons.smart_toy_outlined,
                onTap: () {
                  Navigator.of(context).pop();
                  context.pushRoute(McpRoute());
                },
              ),
            ],
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'app',
        title: context.l10n.app_title,
        icon: Icons.system_update_alt,
        children: [
          SettingsGroupComponent(
            children: [
              ActionSettingTile(
                title: context.l10n.reinstall_project_tracker,
                subtitle: context.l10n.reinstall_project_tracker_message,
                icon: Icons.system_update_alt,
                onTap: () {
                  Navigator.of(context).pop();
                  controller.reinstall(
                    title: context.l10n.reinstall_project_tracker,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'account',
        title: context.l10n.account,
        icon: Icons.person_outline,
        children: [
          AccountSettingsView(
            controller: controller.accountController,
            authSettings: const AppAuthSettings().view,
            texts: getAppAccountSettingsTexts(context),
          ),
        ],
      ),
    ];
  }
}
