import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/enums/story_stage_enum.dart';

class BoardStageWidget extends StatelessWidget {
  const BoardStageWidget({
    super.key,
    required this.stage,
  });

  final StoryStageEnum stage;

  @override
  Widget build(BuildContext context) {
    return StatusChipWidget(
      label: switch (stage) {
        StoryStageEnum.backlog => context.l10n.backlog,
        StoryStageEnum.refining => context.l10n.po_is_writing,
        StoryStageEnum.storyReview => context.l10n.story_to_review,
        StoryStageEnum.planning => context.l10n.tech_lead_is_planning,
        StoryStageEnum.planReview => context.l10n.plan_to_review,
        StoryStageEnum.building => context.l10n.building,
        StoryStageEnum.done => context.l10n.done,
      },
      tone: switch (stage) {
        StoryStageEnum.storyReview ||
        StoryStageEnum.planReview => StatusToneEnum.warning,
        StoryStageEnum.done => StatusToneEnum.positive,
        _ => StatusToneEnum.neutral,
      },
    );
  }
}
