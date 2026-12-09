import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/entities/principle_catalog_entity.dart';
import '../../../domain/dto/entities/principle_group_entity.dart';
import 'principle_group_header.dart';
import 'principle_tile.dart';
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

    Widget section({
      required Widget? header,
      required List<HarnessPrincipleEntity> principles,
    }) => SliverMainAxisGroup(
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverList.builder(
          itemCount: principles.length,
          itemBuilder: (context, index) {
            final principle = principles[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PrincipleTile(
                key: ValueKey(principle.id),
                principle: principle,
                alignment: catalog.alignment?.verdicts[principle.id],
                onTap: () => onTap(principle),
              ),
            );
          },
        ),
      ],
    );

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
                section(
                  header: PrincipleGroupHeader(
                    title: group.title,
                    description: group.description,
                    onEdit: () => onEditGroup(group),
                    onDelete: () => onDeleteGroup(group),
                  ),
                  principles: catalog.principlesIn(group.id),
                ),
              if (ungrouped.isNotEmpty)
                section(
                  header: catalog.groups.isEmpty
                      ? null
                      : PrincipleGroupHeader(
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
