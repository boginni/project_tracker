import 'package:flutter/material.dart';

class ProjectsGroupHeaderWidget extends StatelessWidget {
  const ProjectsGroupHeaderWidget({
    super.key,
    required this.title,
    required this.names,
    required this.selection,
    required this.isExpanded,
    required this.isCurrent,
    required this.onToggle,
    required this.onToggleExpanded,
    this.onOpen,
  });

  final String title;
  final List<String> names;
  final Set<String> selection;
  final bool isExpanded;
  final bool isCurrent;
  final ValueSetter<List<String>> onToggle;
  final VoidCallback onToggleExpanded;

  /// Shows the group in the side panel; null for a setup or the other projects.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final selected = names.where(selection.contains).length;
    final bool? isGroupSelected;

    if (selected == 0 || names.isEmpty) {
      isGroupSelected = false;
    } else if (selected == names.length) {
      isGroupSelected = true;
    } else {
      isGroupSelected = null;
    }

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ListTile(
        selected: isCurrent,
        selectedTileColor: theme.colorScheme.secondaryContainer,
        dense: true,
        contentPadding: const EdgeInsets.only(left: 4, right: 4),
        onTap: onOpen ?? onToggleExpanded,
        leading: Checkbox(
          tristate: true,
          value: isGroupSelected,
          onChanged: names.isEmpty ? null : (_) => onToggle(names),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        trailing: IconButton(
          onPressed: onToggleExpanded,
          icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
        ),
      ),
    );
  }
}
