import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/account_project_entity.dart';
import 'account_project_tile.dart';
import 'account_projects_section_title_widget.dart';

/// The account's [projects], those to clone first.
class AccountProjectsSuccessComponent extends StatelessWidget {
  const AccountProjectsSuccessComponent({
    super.key,
    required this.projects,
    required this.selectedNames,
    required this.cloneResults,
    required this.isBusy,
    required this.onToggle,
    required this.onToggleAll,
  });

  final List<AccountProjectEntity> projects;
  final Set<String> selectedNames;
  final Map<String, GitActionResultEntity> cloneResults;
  final bool isBusy;
  final ValueSetter<AccountProjectEntity> onToggle;
  final VoidCallback onToggleAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final elsewhere = projects
        .where((project) => project.isOnThisMachine == false)
        .toList();
    final here = projects.where((project) => project.isOnThisMachine).toList();
    final hasClonable = elsewhere.any((project) => project.canBeCloned);

    return CustomScrollView(
      shrinkWrap: true,
      slivers: [
        if (elsewhere.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AccountProjectsSectionTitleWidget(
              title: l10n.not_on_this_machine,
              trailing: hasClonable
                  ? TextButton(
                      onPressed: isBusy ? null : onToggleAll,
                      child: Text(l10n.select_all),
                    )
                  : null,
            ),
          ),
          SliverList.builder(
            itemCount: elsewhere.length,
            itemBuilder: (context, index) {
              final project = elsewhere[index];

              return AccountProjectTile(
                project: project,
                isSelected: selectedNames.contains(project.name),
                isEnabled: isBusy == false,
                cloneResult: cloneResults[project.name],
                onToggle: () => onToggle(project),
              );
            },
          ),
        ],
        if (here.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AccountProjectsSectionTitleWidget(
              title: l10n.on_this_machine,
            ),
          ),
          SliverList.builder(
            itemCount: here.length,
            itemBuilder: (context, index) {
              final project = here[index];

              return AccountProjectTile(
                project: project,
                isSelected: false,
                isEnabled: isBusy == false,
                cloneResult: cloneResults[project.name],
                onToggle: () => onToggle(project),
              );
            },
          ),
        ],
      ],
    );
  }
}
