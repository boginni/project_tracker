import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_board_entity.dart';
import '../../../domain/dto/enums/workspace_column_enum.dart';
import 'board_column_widget.dart';

class WorkspaceBoardSuccessComponent extends StatelessWidget {
  const WorkspaceBoardSuccessComponent({
    super.key,
    required this.board,
    required this.onOpenStory,
  });

  final WorkspaceBoardEntity board;
  final ValueSetter<String> onOpenStory;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      itemCount: WorkspaceColumnEnum.values.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final column = WorkspaceColumnEnum.values[index];

        return BoardColumnWidget(
          column: column,
          stories: [
            for (final story in board.stories)
              if (story.column == column) story,
          ],
          onOpenStory: onOpenStory,
        );
      },
    );
  }
}
