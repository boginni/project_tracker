/// Each side of a modified line: the shared start, what changed, the shared end.
class InlinePartsEntity {
  const InlinePartsEntity({required this.oldParts, required this.newParts});

  final List<String> oldParts;
  final List<String> newParts;
}
