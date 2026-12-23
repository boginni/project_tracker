import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_secrets_entity.dart';

class SecretsProjectTile extends StatelessWidget {
  const SecretsProjectTile({super.key, required this.secrets});

  final ProjectSecretsEntity secrets;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      enabled: secrets.hasChanges == false,
      leading: Icon(
        secrets.hasChanges ? Icons.block : Icons.folder_outlined,
        color: secrets.hasChanges ? colorScheme.tertiary : null,
      ),
      title: Text(secrets.project.name),
      subtitle: Text(
        secrets.hasChanges
            ? l10n.its_files_changed_open_it_alone_to_save_them
            : secrets.project.path,
      ),
      trailing: Text(l10n.x_files(secrets.files.length)),
    );
  }
}
