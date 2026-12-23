import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_counts_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';

class GroupMemberTile extends StatelessWidget {
  const GroupMemberTile({
    super.key,
    required this.member,
    required this.counts,
    required this.onTap,
  });

  final ProjectIdentityEntity member;

  /// Null while it loads.
  final GitCountsEntity? counts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = member.icon;
    final counts = this.counts;
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      leading: SizedBox.square(
        dimension: 40,
        child: icon == null
            ? const Icon(Icons.folder_outlined)
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image(image: BytesImage(icon), fit: BoxFit.contain),
              ),
      ),
      title: Text(member.name),
      subtitle: member.description.isEmpty
          ? null
          : Text(
              member.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: counts == null || counts.isGitRepository == false
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                _CountWidget(
                  icon: Icons.edit_note,
                  count: counts.uncommitted,
                  tooltip: context.l10n.uncommitted_work,
                  color: colorScheme.primary,
                ),
                _CountWidget(
                  icon: Icons.arrow_upward,
                  count: counts.toPush,
                  tooltip: context.l10n.local_commits,
                  color: colorScheme.primary,
                ),
                _CountWidget(
                  icon: Icons.arrow_downward,
                  count: counts.toPull,
                  tooltip: context.l10n.remote_commits,
                  color: colorScheme.error,
                ),
              ],
            ),
    );
  }
}

class _CountWidget extends StatelessWidget {
  const _CountWidget({
    required this.icon,
    required this.count,
    required this.tooltip,
    required this.color,
  });

  final IconData icon;
  final int count;
  final String tooltip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final shownColor = count == 0
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : color;

    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 18, color: shownColor),
          Text('$count', style: TextStyle(color: shownColor)),
        ],
      ),
    );
  }
}
