import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import 'secrets_unsaved_widget.dart';

class SecretsCheckResultsComponent extends StatelessWidget {
  const SecretsCheckResultsComponent({
    super.key,
    required this.projects,
    required this.unsavedPaths,
    required this.isOpenedForMany,
    required this.onAdd,
  });

  final List<ProjectIdentityEntity> projects;
  final Map<String, List<String>> unsavedPaths;
  final bool isOpenedForMany;
  final void Function(ProjectIdentityEntity project, List<String> paths) onAdd;

  @override
  Widget build(BuildContext context) {
    final projectsWithUnsaved = projects
        .where((project) => unsavedPaths[project.path]?.isNotEmpty ?? false)
        .toList();

    if (projectsWithUnsaved.isEmpty) {
      return Text(context.l10n.nothing_else_looks_like_a_secret);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final project in projectsWithUnsaved)
          SecretsUnsavedWidget(
            project: project,
            paths: unsavedPaths[project.path] ?? const [],
            showsEachFile: isOpenedForMany == false,
            onAdd: (paths) => onAdd(project, paths),
          ),
      ],
    );
  }
}
