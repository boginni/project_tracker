import 'harness_file_entity.dart';

class ProjectHarnessEntity {
  final bool folderExists;
  final bool isGitRepository;
  final List<HarnessFileEntity> files;

  const ProjectHarnessEntity({
    required this.folderExists,
    required this.isGitRepository,
    required this.files,
  });

  bool get hasClaudeMd => files.any(
    (file) => file.relativePath == 'CLAUDE.md',
  );

  DateTime? get lastModifiedAt {
    DateTime? latest;

    for (final file in files) {
      if (latest == null || file.modifiedAt.isAfter(latest)) {
        latest = file.modifiedAt;
      }
    }

    return latest;
  }
}
