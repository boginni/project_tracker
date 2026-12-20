import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/harness_version_entity.dart';

class VersionTile extends StatelessWidget {
  const VersionTile({
    super.key,
    required this.version,
    required this.onTap,
  });

  final HarnessVersionEntity version;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.commit),
        title: Text(version.message),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${version.shortHash} · '
                '${DateFormat.yMMMd(locale).add_Hm().format(version.date)}',
                style: const TextStyle(fontFamily: 'monospace'),
              ),

              for (final layer in version.layers)
                StatusChipWidget(
                  label: layer,
                  tone: layer.startsWith('projects/')
                      ? StatusToneEnum.neutral
                      : StatusToneEnum.positive,
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
