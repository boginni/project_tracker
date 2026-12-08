import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_file_diff_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/file_change_kind_enum.dart';
import 'package:project_tracker/src/ui/project_detail/components/change_tree_builder.dart';

void main() {
  HarnessFileDiffEntity file(String path) => HarnessFileDiffEntity(
    path: path,
    kind: FileChangeKindEnum.modified,
    lines: const [],
  );

  test(
    'given changed files in nested folders when building the tree then single-child chains merge and entries are sorted',
    () {
      final root = const ChangeTreeBuilder().build([
        file('lib/src/ui/b.dart'),
        file('lib/src/ui/a.dart'),
        file('lib/src/domain/c.dart'),
        file('README.md'),
        file('test/x/y/z_test.dart'),
      ]);

      expect(root.files.map((f) => f.path), ['README.md']);
      expect(root.folders.map((f) => f.name), ['lib/src', 'test/x/y']);
      expect(root.folders.first.path, 'lib/src');
      expect(root.folders.first.folders.map((f) => f.name), ['domain', 'ui']);
      expect(root.folders.first.folders.last.path, 'lib/src/ui');
      expect(
        root.folders.first.folders.last.files.map((f) => f.path),
        ['lib/src/ui/a.dart', 'lib/src/ui/b.dart'],
      );
      expect(root.fileCount, 5);
    },
  );
}
