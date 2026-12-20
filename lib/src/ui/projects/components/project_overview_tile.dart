import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import 'project_fact_widget.dart';

class ProjectOverviewTile extends StatelessWidget {
  const ProjectOverviewTile({
    super.key,
    required this.overview,
    required this.isCurrent,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
    required this.onToggleSelected,
  });

  final ProjectOverviewEntity overview;
  final bool isCurrent;
  final bool isSelected;

  /// Shows a lock where the checkbox goes; unlocked from the project's page.
  final bool isLocked;
  final VoidCallback onTap;
  final VoidCallback onToggleSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final harness = overview.harness;
    final tree = overview.workingTree;
    final claudeMdWarning = harness.hasClaudeMd
        ? null
        : context.l10n.no_claude_md;
    final warning = harness.folderExists
        ? claudeMdWarning
        : context.l10n.folder_not_found;

    return ListTile(
      selected: isCurrent,
      selectedTileColor: colorScheme.secondaryContainer,
      dense: true,
      onTap: onTap,
      contentPadding: const EdgeInsets.only(left: 4, right: 12),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLocked)
            Tooltip(
              message: context.l10n.locked_unlock_it_on_its_page,
              child: const SizedBox.square(
                dimension: 48,
                child: Icon(Icons.lock, size: 18),
              ),
            )
          else
            Checkbox(
              value: isSelected,
              onChanged: (_) => onToggleSelected(),
            ),
          SizedBox.square(
            dimension: 28,
            child: switch (overview.icon) {
              final icon? => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image(
                  image: BytesImage(icon),
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.folder_outlined);
                  },
                ),
              ),
              null => Icon(
                Icons.folder_outlined,
                color: colorScheme.onSurfaceVariant,
              ),
            },
          ),
        ],
      ),
      title: Text(overview.project.name, style: textTheme.titleSmall),
      subtitle: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (warning != null)
            ProjectFactWidget(
              icon: Icons.warning_amber,
              text: warning,
              color: colorScheme.error,
            ),
          if (tree != null) ...[
            ProjectFactWidget(icon: Icons.commit, text: tree.branch),
            if (tree.files.isNotEmpty)
              ProjectFactWidget(
                icon: Icons.edit_note,
                text: context.l10n.x_changed(tree.files.length),
                color: colorScheme.tertiary,
              ),
            if (tree.ahead > 0)
              ProjectFactWidget(
                icon: Icons.arrow_upward,
                text: '${tree.ahead}',
              ),
            if (tree.behind > 0)
              ProjectFactWidget(
                icon: Icons.arrow_downward,
                text: '${tree.behind}',
                color: colorScheme.error,
              ),
          ],
          if (overview.liveAgents > 0)
            ProjectFactWidget(
              icon: Icons.smart_toy_outlined,
              text: '${overview.liveAgents}',
              color: colorScheme.primary,
            ),
        ],
      ),
    );
  }
}
