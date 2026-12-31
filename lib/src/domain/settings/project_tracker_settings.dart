import 'package:feature_settings/feature_settings.dart';
import 'package:feature_agent/feature_agent.dart';

import 'chat_names_setting_entity.dart';
import 'project_names_setting_entity.dart';

class ProjectTrackerSettings extends SettingsPlugin {
  const ProjectTrackerSettings();

  static const chatPermissionMode = EnumSettingEntity<ChatPermissionModeEnum>(
    'chatPermissionMode',
    values: ChatPermissionModeEnum.values,
    defaultValue: ChatPermissionModeEnum.ask,
  );

  /// The projects opened on the agents page, kept there with or without agents.
  static const openProjects = ProjectNamesSettingEntity('openProjects');

  /// Never selectable on the projects page, so no bulk action reaches them.
  static const lockedProjects = ProjectNamesSettingEntity('lockedProjects');

  /// The groups kept on the agents page, by id, as if each were a project.
  static const openGroups = ProjectNamesSettingEntity('openGroups');

  /// Only read to move old chat names into the chats' own records.
  static const chatNames = ChatNamesSettingEntity('chatNames');

  /// The key file that encrypts the projects' secrets in the account.
  static const secretsKeyPath = OptionalTextSettingEntity('secretsKeyPath');

  /// The `tracker/` ledger in use; null for the one the app finds.
  static const trackerFolder = OptionalTextSettingEntity('trackerFolder');

  /// Where projects are created and cloned; null for beside the tracker's repo.
  static const projectsFolder = OptionalTextSettingEntity('projectsFolder');

  /// Saved on this machine, never in the shared `tracker/`.
  static const machineSettings = [trackerFolder, projectsFolder, secretsKeyPath];

  @override
  List<SettingEntity<Object?>> get settings => const [
    trackerFolder,
    projectsFolder,
    secretsKeyPath,
    chatPermissionMode,
    openProjects,
    lockedProjects,
    openGroups,
    chatNames,
  ];
}
