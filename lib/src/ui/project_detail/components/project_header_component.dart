import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_detail_entity.dart';

class ProjectHeaderComponent extends StatelessWidget {
  const ProjectHeaderComponent({
    super.key,
    required this.detail,
    this.trailing,
  });

  final ProjectDetailEntity detail;

  /// Right after the name.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final harness = detail.harness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            if (detail.icon case final icon?)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image(
                  image: BytesImage(icon),
                  width: 48,
                  height: 48,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
            Flexible(
              child: Text(
                detail.project.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            ?trailing,
          ],
        ),
        if (detail.description.isNotEmpty) Text(detail.description),
        SelectableText(
          detail.project.path,
          style: const TextStyle(fontFamily: 'monospace'),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (harness.folderExists == false)
              StatusChipWidget(
                label: context.l10n.folder_not_found,
                tone: StatusToneEnum.negative,
              )
            else ...[
              if (harness.isGitRepository == false)
                StatusChipWidget(
                  label: context.l10n.not_a_git_repository,
                  tone: StatusToneEnum.warning,
                ),
              if (harness.hasClaudeMd == false)
                StatusChipWidget(
                  label: context.l10n.no_claude_md,
                  tone: StatusToneEnum.warning,
                ),
            ],
          ],
        ),
      ],
    );
  }
}
