import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/enums/diff_line_kind_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/file_change_kind_enum.dart';
import 'package:project_tracker/src/external/formats/git_diff_format.dart';

void main() {
  test(
    'given git diff output when parsing then each file has its kind and lines',
    () {
      const output = '''
diff --git a/setups/app/CLAUDE.md b/setups/app/CLAUDE.md
index 1111111..2222222 100644
--- a/setups/app/CLAUDE.md
+++ b/setups/app/CLAUDE.md
@@ -1,2 +1,2 @@
 # Rules
-old line
+new line
diff --git a/groups/music/CLAUDE.md b/groups/music/CLAUDE.md
new file mode 100644
index 0000000..3333333
--- /dev/null
+++ b/groups/music/CLAUDE.md
@@ -0,0 +1 @@
+--- not a header
''';

      final diffs = const GitDiffFormat().parse(output);

      expect(diffs.map((diff) => diff.path), [
        'setups/app/CLAUDE.md',
        'groups/music/CLAUDE.md',
      ]);
      expect(diffs.first.kind, FileChangeKindEnum.modified);
      expect(diffs.first.lines.map((line) => line.kind), [
        DiffLineKindEnum.hunk,
        DiffLineKindEnum.context,
        DiffLineKindEnum.removed,
        DiffLineKindEnum.added,
      ]);
      expect((diffs.first.addedLines, diffs.first.removedLines), (1, 1));
      expect(diffs.last.kind, FileChangeKindEnum.added);
      expect(diffs.last.lines.last.text, '--- not a header');
    },
  );
}
