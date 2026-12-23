import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'projects_success_component.dart';

class ProjectsEmptyComponent extends StatelessWidget {
  const ProjectsEmptyComponent({super.key, required this.header});

  final Widget header;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: ProjectsSuccessComponent.listWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Text(
                          context.l10n.the_project_list_is_empty,
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          context.l10n.add_clone_or_create_projects_message,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        const Expanded(child: SizedBox.shrink()),
      ],
    );
  }
}
