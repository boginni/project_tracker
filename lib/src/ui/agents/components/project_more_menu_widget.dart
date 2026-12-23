import 'package:app_l10n/app_l10n.dart';
import '../../secrets/controllers/secrets_direction_enum.dart';
import '../controllers/open_in_target_enum.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';

/// The More menu of [card]: where to open the project, and Install.
class ProjectMoreMenuWidget extends StatelessWidget {
  const ProjectMoreMenuWidget({
    super.key,
    required this.card,
    required this.onOpenIn,
    required this.onInstall,
    required this.onOpenRemotes,
    required this.onSecrets,
  });

  final OpenProjectStore card;
  final ValueSetter<OpenInTargetEnum> onOpenIn;

  /// The Install action, null for a group of [card]'s kind.
  final VoidCallback? onInstall;

  /// The Git remotes action, null for a group of [card]'s kind.
  final VoidCallback? onOpenRemotes;
  final ValueSetter<SecretsDirectionEnum> onSecrets;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final onInstall = this.onInstall;
    final canInstall = onInstall != null;
    final onOpenRemotes = this.onOpenRemotes;
    final canManageRemotes = onOpenRemotes != null;

    return MenuAnchor(
      controller: card.moreMenuController,
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Text(l10n.open_in, style: textTheme.labelLarge),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.folder_open_outlined),
          onPressed: () => onOpenIn(OpenInTargetEnum.files),
          child: Text(l10n.files),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.android),
          onPressed: () => onOpenIn(OpenInTargetEnum.androidStudio),
          child: Text(l10n.android_studio),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.terminal),
          onPressed: () => onOpenIn(OpenInTargetEnum.terminal),
          child: Text(l10n.terminal),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.lock_outline),
          onPressed: () => onSecrets(SecretsDirectionEnum.push),
          child: Text(l10n.push_secrets),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.lock_open_outlined),
          onPressed: () => onSecrets(SecretsDirectionEnum.pull),
          child: Text(l10n.pull_secrets),
        ),
        if (canInstall || canManageRemotes) const Divider(),
        if (canManageRemotes)
          MenuItemButton(
            leadingIcon: const Icon(Icons.cloud_outlined),
            onPressed: onOpenRemotes,
            child: Text(l10n.git_remotes),
          ),
        if (canInstall) ...[
          MenuItemButton(
            leadingIcon: const Icon(Icons.install_desktop),
            onPressed: onInstall,
            child: Text(l10n.install),
          ),
        ],
      ],
      builder: (context, menu, child) {
        return TextButton.icon(
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.more_horiz),
          label: Text(l10n.more),
        );
      },
    );
  }
}
