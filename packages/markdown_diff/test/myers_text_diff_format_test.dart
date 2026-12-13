import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_diff/markdown_diff.dart';

void main() {
  const differ = MyersTextDiffFormat();

  List<DiffRowTypeEnum> types(String a, String b) =>
      differ.diff(a, b).map((row) => row.type).toList();

  test('given identical texts when diffing then every row is equal', () {
    expect(types('a\nb\n', 'a\nb\n'), [
      DiffRowTypeEnum.equal,
      DiffRowTypeEnum.equal,
    ]);
  });

  test('given an empty old text when diffing then every row is added', () {
    final rows = differ.diff('', '# Title\nbody');

    expect(rows.map((row) => row.type), everyElement(DiffRowTypeEnum.added));
    expect(rows.map((row) => row.rightNumber), [1, 2]);
  });

  test('given a replaced line when diffing then it is one modified row', () {
    final rows = differ.diff('a\nb\nc', 'a\nB\nc');

    expect(rows.map((row) => row.type), [
      DiffRowTypeEnum.equal,
      DiffRowTypeEnum.modified,
      DiffRowTypeEnum.equal,
    ]);
    expect(rows[1].left, 'b');
    expect(rows[1].right, 'B');
  });

  test(
    'given insertions and deletions when diffing then line numbers are kept and both sides can be rebuilt',
    () {
      const a = 'one\ntwo\nthree\nfour\nfive';
      const b = 'zero\none\nthree\n3.5\nfive\nsix';
      final rows = differ.diff(a, b);

      expect(
        rows.where((row) => row.left != null).map((row) => row.left).join('\n'),
        a,
      );
      expect(
        rows
            .where((row) => row.right != null)
            .map((row) => row.right)
            .join('\n'),
        b,
      );
    },
  );

  test(
    'given a long unchanged run when folding then it collapses around the changes and expands on request',
    () {
      final rows = differ.diff(
        List.generate(20, (index) => 'line $index').join('\n'),
        [
          for (var index = 0; index < 20; index++)
            index == 10 ? 'changed' : 'line $index',
        ].join('\n'),
      );

      final folded = foldUnchanged(rows);
      final folds = folded.whereType<FoldRowEntity>().toList();

      expect(folds, hasLength(2));
      expect(
        foldUnchanged(rows, expanded: {folds.first.id}),
        hasLength(
          folded.length - 1 + folds.first.hidden.length,
        ),
      );
    },
  );

  test(
    'given a changed middle when splitting the change then prefix and suffix are kept',
    () {
      final parts = inlineChange('keep this one', 'keep that one');

      expect(parts.oldParts, ['keep th', 'is', ' one']);
      expect(parts.newParts, ['keep th', 'at', ' one']);
    },
  );
}
