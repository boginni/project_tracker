import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';

class SecretsUnsavedWidget extends StatelessWidget {
  const SecretsUnsavedWidget({
    super.key,
    required this.project,
    required this.paths,
    required this.showsEachFile,
    required this.onAdd,
  });

  final ProjectIdentityEntity project;
  final List<String> paths;
  final bool showsEachFile;
  final ValueSetter<List<String>> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (showsEachFile == false) {
      return ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.search, color: theme.colorScheme.tertiary),
        title: Text(project.name),
        subtitle: Text(l10n.x_files_look_like_secrets(paths.length)),
        trailing: TextButton(
          onPressed: () => onAdd(paths),
          child: Text(l10n.add_all),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.these_look_like_secrets_and_are_not_saved,
                style: theme.textTheme.labelLarge,
              ),
            ),
            TextButton(
              onPressed: () => onAdd(paths),
              child: Text(l10n.add_all),
            ),
          ],
        ),

        for (final path in paths)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.search, color: theme.colorScheme.tertiary),
            title: Text(path),
            trailing: TextButton(
              onPressed: () => onAdd([path]),
              child: Text(l10n.add),
            ),
          ),
      ],
    );
  }
}
