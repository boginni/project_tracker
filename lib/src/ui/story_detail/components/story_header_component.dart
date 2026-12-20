import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_story_entity.dart';
import 'story_stage_widget.dart';

class StoryHeaderComponent extends StatelessWidget {
  const StoryHeaderComponent({
    super.key,
    required this.story,
  });

  final WorkspaceStoryEntity story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 12,
          children: [
            Flexible(
              child: Text(story.title, style: theme.textTheme.headlineSmall),
            ),
            StoryStageWidget(stage: story.stage),
          ],
        ),
        if (story.request.isNotEmpty)
          SelectableText(story.request, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
