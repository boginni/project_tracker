import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/app_folders_entity.dart';

class FoldersSettingsComponent extends StatelessWidget {
  const FoldersSettingsComponent({
    super.key,
    required this.folders,
    required this.trackerFolder,
    required this.projectsFolder,
    required this.onPickTracker,
    required this.onPickProjects,
    required this.onUseDefaults,
  });

  /// The folders in use since the app opened.
  final AppFoldersEntity folders;
  final String? trackerFolder;
  final String? projectsFolder;
  final VoidCallback onPickTracker;
  final VoidCallback onPickProjects;
  final VoidCallback onUseDefaults;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTrackerChanged = trackerFolder != folders.chosenTrackerDirectory;
    final isProjectsChanged = projectsFolder != folders.chosenProjectsDirectory;
    final needsRestart = isTrackerChanged || isProjectsChanged;
    final hasChoice = trackerFolder != null || projectsFolder != null;
    final defaultTrackerText = isTrackerChanged
        ? l10n.default_folder
        : l10n.default_x(folders.trackerDirectory);
    final defaultProjectsText = needsRestart
        ? l10n.default_folder
        : l10n.default_x(folders.projectsDirectory);

    return SettingsGroupComponent(
      hint: needsRestart
          ? l10n.restart_the_app_to_use_the_new_folders
          : l10n.these_folders_are_saved_only_on_this_computer,
      children: [
        ActionSettingTile(
          title: l10n.tracker_folder,
          subtitle: trackerFolder ?? defaultTrackerText,
          icon: Icons.inventory_2_outlined,
          trailingIcon: Icons.folder_open_outlined,
          onTap: onPickTracker,
        ),
        ActionSettingTile(
          title: l10n.projects_folder,
          subtitle: projectsFolder ?? defaultProjectsText,
          icon: Icons.folder_copy_outlined,
          trailingIcon: Icons.folder_open_outlined,
          onTap: onPickProjects,
        ),
        if (hasChoice)
          ActionSettingTile(
            title: l10n.use_the_default_folders,
            icon: Icons.restart_alt,
            onTap: onUseDefaults,
          ),
      ],
    );
  }
}
