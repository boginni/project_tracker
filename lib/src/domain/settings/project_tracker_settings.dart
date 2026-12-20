import 'package:feature_settings/feature_settings.dart';

import '../dto/enums/chat_permission_mode_enum.dart';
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

  @override
  List<SettingEntity<Object?>> get settings => const [
    chatPermissionMode,
    openProjects,
    lockedProjects,
  ];
}
