import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/harness_file_entity.dart';

class HarnessFilesComponent extends StatelessWidget {
  const HarnessFilesComponent({
    super.key,
    required this.files,
    required this.onOpen,
  });

  final List<HarnessFileEntity> files;
  final ValueSetter<HarnessFileEntity> onOpen;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final format = DateFormat.yMMMd(locale).add_Hm();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.harness_files,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (files.isEmpty) Text(context.l10n.no_harness_files),

        for (final file in files)
          ListTile(
            dense: true,
            onTap: () => onOpen(file),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(
              file.relativePath,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            subtitle: Text(
              context.l10n.modified_x(format.format(file.modifiedAt)),
            ),
            trailing: file.hasUncommittedChanges
                ? StatusChipWidget(
                    label: context.l10n.uncommitted,
                    tone: StatusToneEnum.warning,
                  )
                : null,
          ),
      ],
    );
  }
}
