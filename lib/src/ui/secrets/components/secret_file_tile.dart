import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../domain/dto/entities/secret_file_entity.dart';
import '../../../domain/dto/entities/secret_file_status_enum.dart';

class SecretFileTile extends StatelessWidget {
  const SecretFileTile({super.key, required this.file});

  final SecretFileEntity file;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final icon = switch (file.status) {
      SecretFileStatusEnum.same => Icons.check_circle_outline,
      SecretFileStatusEnum.changed => Icons.edit_note,
      SecretFileStatusEnum.notInstalled => Icons.download_outlined,
    };

    final color = switch (file.status) {
      SecretFileStatusEnum.same => colorScheme.primary,
      SecretFileStatusEnum.changed => colorScheme.tertiary,
      SecretFileStatusEnum.notInstalled => colorScheme.onSurfaceVariant,
    };

    final status = switch (file.status) {
      SecretFileStatusEnum.same => null,
      SecretFileStatusEnum.changed => l10n.changed_in_the_project,
      SecretFileStatusEnum.notInstalled => l10n.not_installed,
    };

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.key_outlined),
      title: Text(p.basename(file.path)),
      subtitle: Text(file.path),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (status != null)
            Text(
              status,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: color),
            ),
          Icon(icon, size: 18, color: color),
        ],
      ),
    );
  }
}
