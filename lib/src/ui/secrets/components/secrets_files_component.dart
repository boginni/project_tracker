import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_secrets_entity.dart';
import 'secret_file_tile.dart';
import 'secrets_project_tile.dart';

/// QUIRK: opened for many, it lists the projects; for one, each file.
class SecretsFilesComponent extends StatelessWidget {
  const SecretsFilesComponent({
    super.key,
    required this.secrets,
    required this.isOpenedForMany,
  });

  final List<ProjectSecretsEntity> secrets;
  final bool isOpenedForMany;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    if (isOpenedForMany) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final project in secrets) SecretsProjectTile(secrets: project),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final project in secrets) ...[
          if (secrets.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(project.project.name, style: textTheme.labelLarge),
            ),
          Text(project.project.path, style: textTheme.bodySmall),
          if (project.files.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.no_files_in_its_secrets_folder),
            ),

          for (final file in project.files) SecretFileTile(file: file),
        ],
      ],
    );
  }
}
