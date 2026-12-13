import 'package:flutter/material.dart';
import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/enums/alignment_verdict_enum.dart';
import 'principle_tile.dart';

class PrincipleGroupComponent extends StatelessWidget {
  const PrincipleGroupComponent({
    super.key,
    required this.header,
    required this.principles,
    required this.verdicts,
    required this.onTap,
  });

  final Widget? header;
  final List<HarnessPrincipleEntity> principles;
  final Map<String, AlignmentVerdictEnum> verdicts;
  final ValueSetter<HarnessPrincipleEntity> onTap;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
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
                alignment: verdicts[principle.id],
                onTap: () => onTap(principle),
              ),
            );
          },
        ),
      ],
    );
  }
}
