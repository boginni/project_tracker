import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/account_project_entity.dart';

class AccountProjectTile extends StatelessWidget {
  const AccountProjectTile({
    super.key,
    required this.project,
    required this.isSelected,
    required this.isEnabled,
    required this.cloneResult,
    required this.onToggle,
  });

  final AccountProjectEntity project;
  final bool isSelected;
  final bool isEnabled;
  final GitActionResultEntity? cloneResult;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final remoteUrl = project.remoteUrl;
    final cloneResult = this.cloneResult;
    final status = switch (project) {
      AccountProjectEntity(isOnThisMachine: false, isTracked: true) =>
        l10n.added_not_cloned,
      AccountProjectEntity(isOnThisMachine: false) => null,
      AccountProjectEntity(isSaved: true) => l10n.saved_in_the_account,
      _ => l10n.not_saved_yet,
    };

    return ListTile(
      dense: true,
      enabled: isEnabled,
      onTap: project.canBeCloned ? onToggle : null,
      leading: project.isOnThisMachine
          ? Icon(Icons.computer, color: colorScheme.onSurfaceVariant)
          : Checkbox(
              value: isSelected,
              onChanged: project.canBeCloned && isEnabled
                  ? (_) => onToggle()
                  : null,
            ),
      title: Text(project.name),
      subtitle: remoteUrl == null
          ? Row(
              spacing: 4,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 14,
                  color: colorScheme.error,
                ),
                Text(
                  project.isOnThisMachine
                      ? l10n.no_remote_it_cant_be_cloned_on_another_machine
                      : l10n.no_remote_cant_be_cloned,
                  style: TextStyle(color: colorScheme.error),
                ),
              ],
            )
          : Text(remoteUrl, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: switch (cloneResult) {
        GitActionResultEntity(isSuccess: false, :final output) => Tooltip(
          message: output.isEmpty ? l10n.clone_failed : output,
          child: Icon(Icons.error_outline, color: colorScheme.error),
        ),
        GitActionResultEntity(isSuccess: true, :final repository) => Tooltip(
          message: l10n.cloned_into_x(repository.path),
          child: Icon(Icons.check_circle, color: colorScheme.primary),
        ),
        null when status != null => Text(
          status,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: project.isSaved
                ? colorScheme.onSurfaceVariant
                : colorScheme.tertiary,
          ),
        ),
        null => null,
      },
    );
  }
}
