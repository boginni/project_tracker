import 'harness_principle_entity.dart';
import 'principle_group_entity.dart';
import 'principle_suggestion_entity.dart';

class PrincipleDetailEntity {
  final HarnessPrincipleEntity principle;
  final List<PrincipleGroupEntity> groups;
  final PrincipleSuggestionEntity? suggestion;

  const PrincipleDetailEntity({
    required this.principle,
    required this.groups,
    this.suggestion,
  });

  PrincipleGroupEntity? get group =>
      groups.where((group) => group.id == principle.groupId).firstOrNull;

  @override
  bool operator ==(Object other) =>
      other is PrincipleDetailEntity &&
      other.principle == principle &&
      other.suggestion == suggestion &&
      _sameGroups(other.groups, groups);

  @override
  int get hashCode =>
      Object.hash(principle, suggestion, Object.hashAll(groups));

  static bool _sameGroups(
    List<PrincipleGroupEntity> groups,
    List<PrincipleGroupEntity> otherGroups,
  ) {
    if (groups.length != otherGroups.length) {
      return false;
    }

    for (var i = 0; i < groups.length; i++) {
      if (groups[i] != otherGroups[i]) {
        return false;
      }
    }

    return true;
  }
}
