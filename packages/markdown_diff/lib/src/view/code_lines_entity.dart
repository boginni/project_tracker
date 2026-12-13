import '../diff/diff_row_entity.dart';

/// The numbers of the lines inside a fenced code block, on each side.
class CodeLinesEntity {
  const CodeLinesEntity({required this.oldNumbers, required this.newNumbers});

  factory CodeLinesEntity.of(List<DiffRowEntity> rows) => CodeLinesEntity(
    oldNumbers: _codeNumbersIn({
      for (final row in rows) ?row.leftNumber: row.left ?? '',
    }),
    newNumbers: _codeNumbersIn({
      for (final row in rows) ?row.rightNumber: row.right ?? '',
    }),
  );

  final Set<int> oldNumbers;
  final Set<int> newNumbers;

  static Set<int> _codeNumbersIn(Map<int, String> lines) {
    final codeNumbers = <int>{};
    var isInCode = false;

    for (final number in lines.keys.toList()..sort()) {
      final isFence = lines[number]!.trimLeft().startsWith('```');

      if (isInCode || isFence) {
        codeNumbers.add(number);
      }

      if (isFence) {
        isInCode = !isInCode;
      }
    }

    return codeNumbers;
  }
}
