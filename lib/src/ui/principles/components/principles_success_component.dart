import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/entities/principle_catalog_entity.dart';
import '../../../domain/dto/entities/principle_group_entity.dart';
import 'principle_group_component.dart';
import 'principle_group_header_widget.dart';
import 'principles_alignment_card.dart';

class PrinciplesSuccessComponent extends StatelessWidget {
  const PrinciplesSuccessComponent({
    super.key,
    required this.catalog,
    required this.onTap,
    required this.onEditGroup,
    required this.onDeleteGroup,
    required this.onOpenAlignment,
  });

  final PrincipleCatalogEntity catalog;
  final ValueSetter<HarnessPrincipleEntity> onTap;
  final ValueSetter<PrincipleGroupEntity> onEditGroup;
  final ValueSetter<PrincipleGroupEntity> onDeleteGroup;
  final ValueSetter<String> onOpenAlignment;

  @override
  Widget build(BuildContext context) {
    final ungrouped = catalog.principlesIn(null);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (catalog.alignment case final alignment?)
                SliverToBoxAdapter(
                  child: PrinciplesAlignmentCard(
                    alignment: alignment,
                    onOpen: () => onOpenAlignment(alignment.runId),
                  ),
                ),

              for (final group in catalog.groups)
                PrincipleGroupComponent(
                  verdicts: catalog.alignment?.verdicts ?? const {},
                  onTap: onTap,
                  header: PrincipleGroupHeaderWidget(
                    title: group.title,
                    description: group.description,
                    onEdit: () => onEditGroup(group),
                    onDelete: () => onDeleteGroup(group),
                  ),
                  principles: catalog.principlesIn(group.id),
                ),

              if (ungrouped.isNotEmpty)
                PrincipleGroupComponent(
                  verdicts: catalog.alignment?.verdicts ?? const {},
                  onTap: onTap,
                  header: catalog.groups.isEmpty
                      ? null
                      : PrincipleGroupHeaderWidget(
                          title: context.l10n.no_group,
                          description: '',
                        ),
                  principles: ungrouped,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
