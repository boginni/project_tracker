import 'diff_row.dart';
import 'diff_row_type_enum.dart';
import 'text_differ.dart';

enum _OperationEnum { equal, insert, delete }

// Myers' O(ND) line diff; a run of deletions followed by insertions is paired into `modified` rows.
class MyersTextDiffer implements TextDiffer {
  const MyersTextDiffer();

  @override
  List<DiffRow> diff(String oldText, String newText) {
    final a = _lines(oldText);
    final b = _lines(newText);
    return _toRows(_myers(a, b), a, b);
  }

  static List<String> _lines(String text) {
    if (text.isEmpty) return const [];
    final lines = text.replaceAll('\r\n', '\n').split('\n');
    if (lines.last.isEmpty) lines.removeLast();
    return lines;
  }

  static List<_OperationEnum> _myers(List<String> a, List<String> b) {
    final n = a.length;
    final m = b.length;
    final max = n + m;
    final offset = max + 1;
    final v = List<int>.filled(2 * max + 3, 0);
    final trace = <List<int>>[];

    search:
    for (var d = 0; d <= max; d++) {
      trace.add(List.of(v));
      for (var k = -d; k <= d; k += 2) {
        var x = (k == -d || (k != d && v[offset + k - 1] < v[offset + k + 1]))
            ? v[offset + k + 1]
            : v[offset + k - 1] + 1;
        var y = x - k;
        while (x < n && y < m && a[x] == b[y]) {
          x++;
          y++;
        }
        v[offset + k] = x;
        if (x >= n && y >= m) break search;
      }
    }

    final ops = <_OperationEnum>[];
    var x = n;
    var y = m;
    for (var d = trace.length - 1; d >= 0; d--) {
      final vd = trace[d];
      final k = x - y;
      final prevK =
          (k == -d || (k != d && vd[offset + k - 1] < vd[offset + k + 1]))
          ? k + 1
          : k - 1;
      final prevX = vd[offset + prevK];
      final prevY = prevX - prevK;
      while (x > prevX && y > prevY) {
        ops.add(_OperationEnum.equal);
        x--;
        y--;
      }
      if (d > 0) {
        if (x == prevX) {
          ops.add(_OperationEnum.insert);
          y--;
        } else {
          ops.add(_OperationEnum.delete);
          x--;
        }
      }
    }
    return ops.reversed.toList();
  }

  static List<DiffRow> _toRows(
    List<_OperationEnum> ops,
    List<String> a,
    List<String> b,
  ) {
    final rows = <DiffRow>[];
    var i = 0;
    var j = 0;
    final deleted = <int>[];
    final inserted = <int>[];

    void flush() {
      final paired = deleted.length < inserted.length
          ? deleted.length
          : inserted.length;
      for (var p = 0; p < paired; p++) {
        rows.add(
          DiffRow(
            type: DiffRowTypeEnum.modified,
            left: a[deleted[p]],
            right: b[inserted[p]],
            leftNumber: deleted[p] + 1,
            rightNumber: inserted[p] + 1,
          ),
        );
      }
      for (final d in deleted.skip(paired)) {
        rows.add(
          DiffRow(type: DiffRowTypeEnum.removed, left: a[d], leftNumber: d + 1),
        );
      }
      for (final s in inserted.skip(paired)) {
        rows.add(
          DiffRow(type: DiffRowTypeEnum.added, right: b[s], rightNumber: s + 1),
        );
      }
      deleted.clear();
      inserted.clear();
    }

    for (final op in ops) {
      switch (op) {
        case _OperationEnum.equal:
          flush();
          rows.add(
            DiffRow(
              type: DiffRowTypeEnum.equal,
              left: a[i],
              right: b[j],
              leftNumber: i + 1,
              rightNumber: j + 1,
            ),
          );
          i++;
          j++;
        case _OperationEnum.delete:
          deleted.add(i++);
        case _OperationEnum.insert:
          inserted.add(j++);
      }
    }
    flush();
    return rows;
  }
}
