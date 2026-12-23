import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/open_project_store.dart';

/// The branch checked out in [state], or how many a group has.
class ProjectBranchWidget extends StatelessWidget {
  const ProjectBranchWidget({super.key, required this.state});

  final OpenProjectGitState state;

  static const height = 24.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final branches = switch (state) {
      OpenProjectGitSuccessState(:final git) => git.branches,
      _ => const <String>{},
    };

    final text = switch (branches.length) {
      0 => null,
      1 => branches.single,
      final count => context.l10n.x_branches(count),
    };

    return SizedBox(
      height: height,
      child: text == null
          ? null
          : Row(
              spacing: 6,
              children: [
                Icon(
                  Icons.call_split,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                Expanded(
                  child: Tooltip(
                    message: branches.join('\n'),
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
