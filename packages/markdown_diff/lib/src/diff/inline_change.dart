({List<String> left, List<String> right}) inlineChange(
  String left,
  String right,
) {
  var start = 0;
  final minLen = left.length < right.length ? left.length : right.length;
  while (start < minLen && left[start] == right[start]) {
    start++;
  }
  var endL = left.length;
  var endR = right.length;
  while (endL > start && endR > start && left[endL - 1] == right[endR - 1]) {
    endL--;
    endR--;
  }
  return (
    left: [
      left.substring(0, start),
      left.substring(start, endL),
      left.substring(endL),
    ],
    right: [
      right.substring(0, start),
      right.substring(start, endR),
      right.substring(endR),
    ],
  );
}
