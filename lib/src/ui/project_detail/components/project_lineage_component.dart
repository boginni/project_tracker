import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_tree_entity.dart';
import '../../../domain/dto/entities/project_lineage_entity.dart';

class ProjectLineageComponent extends StatelessWidget {
  const ProjectLineageComponent({
    super.key,
    required this.lineage,
    required this.tree,
    required this.onOpenFile,
    required this.onSetParent,
  });

  final ProjectLineageEntity lineage;
  final HarnessTreeEntity tree;
  final ValueSetter<String> onOpenFile;
  final void Function({String? setupId, String? groupId}) onSetParent;

  static const _none = '';

  String get selectedValue {
    if (lineage.group case final group?) {
      return 'group:${group.id}';
    }

    if (lineage.setup case final setup?) {
      return 'setup:${setup.id}';
    }

    return _none;
  }

  void onChanged(String? value) {
    if (value == null || value == selectedValue) {
      return;
    }

    final [kind, id] = value == _none ? ['', ''] : value.split(':');

    onSetParent(
      setupId: kind == 'setup' ? id : null,
      groupId: kind == 'group' ? id : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final setup = lineage.setup;
    final group = lineage.group;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 320,
              child: DropdownButtonFormField<String>(
                key: ValueKey(selectedValue),
                initialValue: selectedValue,
                decoration: InputDecoration(labelText: context.l10n.based_on),
                items: [
                  DropdownMenuItem(
                    value: _none,
                    child: Text(context.l10n.no_setup),
                  ),
                  for (final node in tree.setups) ...[
                    DropdownMenuItem(
                      value: 'setup:${node.setup.id}',
                      child: Text(node.setup.name),
                    ),
                    for (final groupNode in node.groups)
                      DropdownMenuItem(
                        value: 'group:${groupNode.group.id}',
                        child: Text(
                          '${node.setup.name} › ${groupNode.group.name}',
                        ),
                      ),
                  ],
                ],
                onChanged: onChanged,
              ),
            ),
            if (setup != null)
              ActionChip(
                avatar: const Icon(Icons.description_outlined, size: 18),
                label: Text('${setup.name} · CLAUDE.md'),
                onPressed: () => onOpenFile(setup.claudeMdPath),
              ),
            if (group != null)
              ActionChip(
                avatar: const Icon(Icons.description_outlined, size: 18),
                label: Text('${group.name} · CLAUDE.md'),
                onPressed: () => onOpenFile(group.claudeMdPath),
              ),
          ],
        ),
        if (setup != null && lineage.isOutdated)
          Row(
            spacing: 8,
            children: [
              StatusChipWidget(
                label: lineage.neverSynced
                    ? context.l10n.never_synced
                    : context.l10n.x_versions_behind(lineage.versionsBehind),
                tone: StatusToneEnum.warning,
                icon: Icons.sync_problem,
              ),
              Expanded(
                child: Text(context.l10n.layer_changed_since_sync_ask_claude),
              ),
            ],
          ),
      ],
    );
  }
}
