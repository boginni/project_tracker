import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_counts_entity.dart';
import '../../../domain/dto/entities/project_group_detail_entity.dart';
import '../../../domain/dto/entities/project_identity_entity.dart';
import 'group_kpi_widget.dart';
import 'group_member_tile.dart';

class GroupDetailSuccessComponent extends StatelessWidget {
  const GroupDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.countsByPath,
    required this.onOpenProject,
  });

  final ProjectGroupDetailEntity detail;

  /// Null while they load.
  final Map<String, GitCountsEntity>? countsByPath;
  final ValueSetter<ProjectIdentityEntity> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final countsByPath = this.countsByPath;
    final total = countsByPath?.values.fold(
      GitCountsEntity.zero,
      (sum, counts) => sum + counts,
    );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: GroupKpiWidget(
                    count: total?.uncommitted,
                    label: l10n.uncommitted_work,
                    icon: Icons.edit_note,
                  ),
                ),
                Expanded(
                  child: GroupKpiWidget(
                    count: total?.toPush,
                    label: l10n.local_commits,
                    icon: Icons.arrow_upward,
                  ),
                ),
                Expanded(
                  child: GroupKpiWidget(
                    count: total?.toPull,
                    label: l10n.remote_commits,
                    icon: Icons.arrow_downward,
                    isWarning: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          sliver: SliverToBoxAdapter(
            child: Text(
              l10n.x_projects(detail.members.length),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ),
        SliverList.builder(
          itemCount: detail.members.length,
          itemBuilder: (context, index) {
            final member = detail.members[index];

            return GroupMemberTile(
              member: member,
              counts: countsByPath?[member.path],
              onTap: () => onOpenProject(member),
            );
          },
        ),
      ],
    );
  }
}
