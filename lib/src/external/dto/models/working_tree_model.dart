import '../../../domain/dto/entities/working_tree_entity.dart';
import '../../../domain/dto/entities/working_tree_file_entity.dart';

class WorkingTreeModel extends WorkingTreeEntity {
  const WorkingTreeModel({
    required super.branch,
    super.ahead,
    super.behind,
    super.files,
  });

  factory WorkingTreeModel.parse(String porcelain) {
    var branch = '';
    var ahead = 0;
    var behind = 0;
    final files = <WorkingTreeFileEntity>[];

    for (final line in porcelain.split('\n')) {
      if (line.startsWith('## ')) {
        final header = line.substring(3);

        branch = header.split('...').first.split(' ').first;
        ahead = _countAfter(header, 'ahead');
        behind = _countAfter(header, 'behind');
      } else if (line.length > 3) {
        final path = line.substring(3);

        files.add(
          WorkingTreeFileEntity(
            path: path.contains(' -> ') ? path.split(' -> ').last : path,
            status: line.substring(0, 2).trim(),
          ),
        );
      }
    }

    return WorkingTreeModel(
      branch: branch.replaceFirst('No commits yet on ', ''),
      ahead: ahead,
      behind: behind,
      files: files,
    );
  }

  static int _countAfter(String header, String word) {
    final match = RegExp('$word (\\d+)').firstMatch(header);

    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }
}
