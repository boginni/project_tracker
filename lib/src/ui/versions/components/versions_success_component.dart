import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_history_entity.dart';
import '../../../domain/dto/entities/harness_version_entity.dart';
import '../controllers/commit_store.dart';
import 'pending_changes_component.dart';
import 'version_tile.dart';

class VersionsSuccessComponent extends StatelessWidget {
  const VersionsSuccessComponent({
    super.key,
    required this.history,
    required this.expandedPaths,
    required this.commitStore,
    required this.onToggleFile,
    required this.onCommit,
    required this.onTapVersion,
  });

  final HarnessHistoryEntity history;
  final Set<String> expandedPaths;
  final CommitStore commitStore;
  final ValueSetter<String> onToggleFile;
  final VoidCallback onCommit;
  final ValueSetter<HarnessVersionEntity> onTapVersion;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PendingChangesComponent(
          changes: history.pendingChanges,
          expandedPaths: expandedPaths,
          commitStore: commitStore,
          onToggleFile: onToggleFile,
          onCommit: onCommit,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.versions,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (history.versions.isEmpty) Text(context.l10n.no_versions_yet),

        for (final version in history.versions)
          VersionTile(version: version, onTap: () => onTapVersion(version)),
      ],
    );
  }
}
