/// The ids of what is kept in `tracker/`: a number that goes up, and the title.
class TrackerIdFormat {
  const TrackerIdFormat();

  String next(Iterable<String> usedIds, String slug) {
    final highestNumber = usedIds
        .map((id) => int.tryParse(id.split('-').first) ?? 0)
        .fold(0, (highest, number) => number > highest ? number : highest);
    final number = '${highestNumber + 1}'.padLeft(4, '0');

    return slug.isEmpty ? number : '$number-$slug';
  }

  String slug(String title, {required String fallback, int longest = 48}) {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final shortSlug = slug.length > longest
        ? slug.substring(0, longest).replaceAll(RegExp(r'-+$'), '')
        : slug;

    return shortSlug.isEmpty ? fallback : shortSlug;
  }

  String unique(String id, Set<String> usedIds) {
    var uniqueId = id;
    var suffix = 2;

    while (usedIds.contains(uniqueId)) {
      uniqueId = '$id-${suffix++}';
    }

    return uniqueId;
  }
}
