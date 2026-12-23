import 'package:app_l10n/app_l10n.dart';
import '../controllers/open_in_target_enum.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';

/// A card's More menu: where to open the project.
class ProjectMoreMenuWidget extends StatelessWidget {
  const ProjectMoreMenuWidget({
    super.key,
    required this.card,
    required this.onOpenIn,
  });

  final OpenProjectStore card;
  final ValueSetter<OpenInTargetEnum> onOpenIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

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
