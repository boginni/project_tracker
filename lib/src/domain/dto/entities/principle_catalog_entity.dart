import '../enums/principle_status_enum.dart';
import 'harness_principle_entity.dart';
import 'principle_alignment_summary_entity.dart';
import 'principle_group_entity.dart';

class PrincipleCatalogEntity {
  final List<PrincipleGroupEntity> groups;
  final List<HarnessPrincipleEntity> principles;
  final PrincipleAlignmentSummaryEntity? alignment;

  const PrincipleCatalogEntity({
    required this.groups,
    required this.principles,
    this.alignment,
  });

  bool get isEmpty => groups.isEmpty && principles.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is PrincipleCatalogEntity &&
      other.alignment == alignment &&
      _sameItems(other.groups, groups) &&
      _sameItems(other.principles, principles);

  @override
  int get hashCode => Object.hash(
    alignment,
    Object.hashAll(groups),
    Object.hashAll(principles),
  );

  static bool _sameItems<T>(List<T> items, List<T> otherItems) {
    if (items.length != otherItems.length) {
      return false;
    }

    for (var i = 0; i < items.length; i++) {
      if (items[i] != otherItems[i]) {
        return false;
      }
    }

    return true;
  }

  List<HarnessPrincipleEntity> principlesIn(String? groupId) {
    final knownGroupIds = {for (final group in groups) group.id};
    final inGroup = principles.where((principle) {
      final belongsToKnownGroup = knownGroupIds.contains(principle.groupId);

      return groupId == null
          ? !belongsToKnownGroup
          : principle.groupId == groupId;
    }).toList();

    return inGroup..sort(_activeFirstThenMostImportant);
  }

  static int _activeFirstThenMostImportant(
    HarnessPrincipleEntity principle,
    HarnessPrincipleEntity otherPrinciple,
  ) {
    int rank(HarnessPrincipleEntity principle) =>
        principle.status == PrincipleStatusEnum.active ? 0 : 1;

    final byStatus = rank(principle).compareTo(rank(otherPrinciple));

    return byStatus != 0
        ? byStatus
        : otherPrinciple.importance.compareTo(principle.importance);
  }
}
