import 'package:feature_settings/feature_settings.dart';

import '../dto/enums/chat_permission_mode_enum.dart';

class ProjectTrackerSettings extends SettingsPlugin {
  const ProjectTrackerSettings();

  static const chatPermissionMode = EnumSettingEntity<ChatPermissionModeEnum>(
    'chatPermissionMode',
    values: ChatPermissionModeEnum.values,
    defaultValue: ChatPermissionModeEnum.ask,
  );

  @override
  List<SettingEntity<Object?>> get settings => const [chatPermissionMode];
}
