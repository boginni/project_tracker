import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';

class ProjectOverviewTile extends StatelessWidget {
  const ProjectOverviewTile({
    super.key,
    required this.overview,
    required this.isCurrent,
    required this.isSelected,
    required this.onTap,
    required this.onToggleSelected,
  });

  final ProjectOverviewEntity overview;
  final bool isCurrent;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onToggleSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final harness = overview.harness;
    final tree = overview.workingTree;
    final warning = !harness.folderExists
        ? context.l10n.folder_not_found
        : !harness.hasClaudeMd
        ? context.l10n.no_claude_md
        : null;

    return ListTile(
      selected: isCurrent,
      selectedTileColor: colorScheme.secondaryContainer,
      dense: true,
      onTap: onTap,
      contentPadding: const EdgeInsets.only(left: 4, right: 12),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: isSelected,
            onChanged: (_) => onToggleSelected(),
          ),
          SizedBox.square(
            dimension: 28,
            child: switch (overview.icon) {
              final icon? => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.memory(
                  icon,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.folder_outlined),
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
            _Info(
              icon: Icons.warning_amber,
              text: warning,
              color: colorScheme.error,
            ),
          if (tree != null) ...[
            _Info(icon: Icons.commit, text: tree.branch),
            if (tree.files.isNotEmpty)
              _Info(
                icon: Icons.edit_note,
                text: context.l10n.x_changed(tree.files.length),
                color: colorScheme.tertiary,
              ),
            if (tree.ahead > 0)
              _Info(icon: Icons.arrow_upward, text: '${tree.ahead}'),
            if (tree.behind > 0)
              _Info(
                icon: Icons.arrow_downward,
                text: '${tree.behind}',
                color: colorScheme.error,
              ),
          ],
          if (overview.liveAgents > 0)
            _Info(
              icon: Icons.smart_toy_outlined,
              text: '${overview.liveAgents}',
              color: colorScheme.primary,
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: color,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Icon(icon, size: 14, color: color),
        Text(text, style: style),
      ],
    );
  }
}
