import 'dart:math' as math;

import 'inline_parts_entity.dart';

/// What changed inside a line, between the start and the end both texts share.
InlinePartsEntity inlineChange(String oldLine, String newLine) {
  final shortestLength = math.min(oldLine.length, newLine.length);
  var start = 0;

  while (start < shortestLength && oldLine[start] == newLine[start]) {
    start++;
  }

  var oldEnd = oldLine.length;
  var newEnd = newLine.length;

  while (oldEnd > start &&
      newEnd > start &&
      oldLine[oldEnd - 1] == newLine[newEnd - 1]) {
    oldEnd--;
    newEnd--;
  }

  return InlinePartsEntity(
    oldParts: [
      oldLine.substring(0, start),
      oldLine.substring(start, oldEnd),
      oldLine.substring(oldEnd),
    ],
    newParts: [
      newLine.substring(0, start),
      newLine.substring(start, newEnd),
      newLine.substring(newEnd),
    ],
  );
}
