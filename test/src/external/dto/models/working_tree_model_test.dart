import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/dto/models/working_tree_model.dart';

void main() {
  test(
    'given porcelain output with a branch ahead when parsing then branch, counts and files are read',
    () {
      final tree = WorkingTreeModel.parse(
        '## master...origin/master [ahead 2, behind 1]\n'
        ' M lib/main.dart\n'
        'R  old.dart -> new.dart\n'
        '?? docs/\n',
      );

      expect(tree.branch, 'master');
      expect(tree.ahead, 2);
      expect(tree.behind, 1);
      expect(tree.files.map((f) => (f.status, f.path)), [
        ('M', 'lib/main.dart'),
        ('R', 'new.dart'),
        ('??', 'docs/'),
      ]);
      expect(tree.files.last.isUntracked, isTrue);
    },
  );

  test(
    'given a clean branch without upstream when parsing then it is clean',
    () {
      final tree = WorkingTreeModel.parse('## main\n');

      expect(tree.branch, 'main');
      expect(tree.isClean, isTrue);
    },
  );
}
