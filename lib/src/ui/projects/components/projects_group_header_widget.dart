import 'package:flutter/material.dart';

class ProjectsGroupHeaderWidget extends StatelessWidget {
  const ProjectsGroupHeaderWidget({
    super.key,
    required this.title,
    required this.names,
    required this.selection,
    required this.onToggle,
  });

  final String title;
  final List<String> names;
  final Set<String> selection;
  final ValueSetter<List<String>> onToggle;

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

    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 12),
      child: Row(
        children: [
          Checkbox(
            tristate: true,
            value: isGroupSelected,
            onChanged: names.isEmpty ? null : (_) => onToggle(names),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
