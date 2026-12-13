import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/chat_permission_mode_enum.dart';

class ChatSettingsComponent extends StatelessWidget {
  const ChatSettingsComponent({
    super.key,
    required this.permissionMode,
    required this.onPermissionModeChanged,
  });

  final ChatPermissionModeEnum permissionMode;
  final ValueChanged<ChatPermissionModeEnum> onPermissionModeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsGroupComponent(
      children: [
        ChoiceSettingTile<ChatPermissionModeEnum>(
          title: l10n.permissions_for_new_claude_sessions,
          value: permissionMode,
          onChanged: onPermissionModeChanged,
          options: [
            SettingOptionEntity(
              value: ChatPermissionModeEnum.ask,
              label: l10n.ask_before_acting,
              icon: Icons.front_hand_outlined,
              description: l10n.new_sessions_ask_before_using_a_tool,
            ),
            SettingOptionEntity(
              value: ChatPermissionModeEnum.auto,
              label: l10n.auto_mode,
              icon: Icons.bolt,
              description: l10n.new_sessions_start_in_auto_mode,
            ),
          ],
        ),
      ],
    );
  }
}
