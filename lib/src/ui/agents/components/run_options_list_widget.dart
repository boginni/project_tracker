import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/run_option_kind_enum.dart';
import '../controllers/run_options_editor_store.dart';
import 'run_option_kind_label_widget.dart';
import 'run_option_logo_widget.dart';

/// The run options by name, with adding one of a kind and deleting the chosen one.
class RunOptionsListWidget extends StatelessWidget {
  const RunOptionsListWidget({
    super.key,
    required this.store,
    required this.onSelect,
    required this.onAdd,
    required this.onDelete,
    required this.onDuplicate,
    required this.onReorder,
  });

  final RunOptionsEditorStore store;
  final ValueSetter<int> onSelect;
  final void Function(RunOptionKindEnum kind, String defaultName) onAdd;
  final VoidCallback onDelete;
  final void Function(int index, String copyName) onDuplicate;
  final void Function(bool isGroup, int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              for (final isGroup in [true, false])
                if (store.options.any((option) => option.isGroup == isGroup))
                  ..._section(context, isGroup: isGroup),
            ],
          ),
        ),
        const Divider(height: 1),
        Row(
          children: [
            MenuAnchor(
              menuChildren: [
                MenuItemButton(
                  leadingIcon: const RunOptionLogoWidget(
                    kind: RunOptionKindEnum.flutter,
                  ),
                  onPressed: () =>
                      onAdd(RunOptionKindEnum.flutter, l10n.flutter),
                  child: Text(l10n.flutter),
                ),
                MenuItemButton(
                  leadingIcon: const RunOptionLogoWidget(
                    kind: RunOptionKindEnum.dart,
                  ),
                  onPressed: () => onAdd(RunOptionKindEnum.dart, l10n.dart),
                  child: Text(l10n.dart),
                ),
                MenuItemButton(
                  leadingIcon: const RunOptionLogoWidget(
                    kind: RunOptionKindEnum.python,
                  ),
                  onPressed: () => onAdd(RunOptionKindEnum.python, l10n.python),
                  child: Text(l10n.python),
                ),
                MenuItemButton(
                  leadingIcon: const RunOptionLogoWidget(
                    kind: RunOptionKindEnum.shell,
                  ),
                  onPressed: () =>
                      onAdd(RunOptionKindEnum.shell, l10n.shell_command),
                  child: Text(l10n.shell_command),
                ),
                MenuItemButton(
                  leadingIcon: const RunOptionLogoWidget(
                    kind: RunOptionKindEnum.group,
                  ),
                  onPressed: () => onAdd(RunOptionKindEnum.group, l10n.group),
                  child: Text(l10n.group),
                ),
              ],
              builder: (context, menu, child) {
                return TextButton.icon(
                  onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.add),
                );
              },
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: store.selectedOption == null ? null : onDelete,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _section(BuildContext context, {required bool isGroup}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entries = [
      for (final (index, option) in store.options.indexed)
        if (option.isGroup == isGroup) (index, option),
    ];

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            isGroup ? l10n.groups : l10n.individual_runs,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ),
      SliverReorderableList(
        itemCount: entries.length,
        onReorderItem: (oldIndex, newIndex) =>
            onReorder(isGroup, oldIndex, newIndex),
        itemBuilder: (context, sectionIndex) {
          final (index, option) = entries[sectionIndex];

          return Material(
            key: ValueKey('run-option-$index-${option.name}'),
            type: MaterialType.transparency,
            child: ListTile(
              dense: true,
              selected: index == store.selectedIndex,
              contentPadding: const EdgeInsets.only(left: 4, right: 4),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReorderableDragStartListener(
                    index: sectionIndex,
                    child: Tooltip(
                      message: l10n.drag_to_reorder,
                      child: const MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.drag_indicator, size: 18),
                        ),
                      ),
                    ),
                  ),
                  RunOptionLogoWidget(kind: option.kind),
                ],
              ),
              title: Text(option.name),
              subtitle: RunOptionKindLabelWidget(kind: option.kind),
              trailing: IconButton(
                tooltip: l10n.make_a_copy,
                onPressed: () => onDuplicate(index, l10n.x_copy(option.name)),
                icon: const Icon(Icons.copy_outlined, size: 18),
              ),
              onTap: () => onSelect(index),
            ),
          );
        },
      ),
    ];
  }
}
