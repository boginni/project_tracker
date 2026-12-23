import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

class SecretsSettingsComponent extends StatelessWidget {
  const SecretsSettingsComponent({
    super.key,
    required this.keyPath,
    required this.onPickKey,
    required this.onCreateKey,
  });

  final String? keyPath;
  final VoidCallback onPickKey;
  final VoidCallback onCreateKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsGroupComponent(
      children: [
        ActionSettingTile(
          title: l10n.secrets_key,
          subtitle: keyPath ?? l10n.no_key_chosen,
          icon: Icons.key_outlined,
          trailingIcon: Icons.folder_open_outlined,
          onTap: onPickKey,
        ),
        ActionSettingTile(
          title: l10n.create_a_key,
          subtitle: l10n.create_a_key_message,
          icon: Icons.add_moderator_outlined,
          trailingIcon: Icons.add,
          onTap: onCreateKey,
        ),
      ],
    );
  }
}
