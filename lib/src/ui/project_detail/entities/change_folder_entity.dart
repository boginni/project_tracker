import '../../../domain/dto/entities/harness_file_diff_entity.dart';

/// Changed files by folder. A folder that only holds another is shown with it,
/// as one.
class ChangeFolderEntity {
  final String name;
  final String path;
  final List<ChangeFolderEntity> folders;
  final List<HarnessFileDiffEntity> files;

  const ChangeFolderEntity({
    required this.name,
    required this.path,
    required this.folders,
    required this.files,
  });

  int get fileCount =>
      files.length + folders.fold(0, (sum, folder) => sum + folder.fileCount);

  int get addedLines =>
      files.fold(0, (sum, file) => sum + file.addedLines) +
      folders.fold(0, (sum, folder) => sum + folder.addedLines);

  int get removedLines =>
      files.fold(0, (sum, file) => sum + file.removedLines) +
      folders.fold(0, (sum, folder) => sum + folder.removedLines);
}

ChangeFolderEntity changeFolderOf(
  List<HarnessFileDiffEntity> diffs, {
  String name = '',
  String path = '',
}) {
  final depth = path.isEmpty ? 0 : path.split('/').length;
  final files = <HarnessFileDiffEntity>[];
  final diffsByFolder = <String, List<HarnessFileDiffEntity>>{};

  for (final diff in diffs) {
    final segments = diff.path.split('/');

    if (segments.length == depth + 1) {
      files.add(diff);
    } else {
      (diffsByFolder[segments[depth]] ??= []).add(diff);
    }
  }

  if (path.isNotEmpty && files.isEmpty && diffsByFolder.length == 1) {
    final onlyFolder = diffsByFolder.keys.single;

    return changeFolderOf(
      diffs,
      name: '$name/$onlyFolder',
      path: '$path/$onlyFolder',
    );
  }

  return ChangeFolderEntity(
    name: name,
    path: path,
    folders: [
      for (final MapEntry(key: folder, value: folderDiffs)
          in diffsByFolder.entries)
        changeFolderOf(
          folderDiffs,
          name: folder,
          path: path.isEmpty ? folder : '$path/$folder',
        ),
    ]..sort((folder, otherFolder) => folder.name.compareTo(otherFolder.name)),
    files: files
      ..sort((file, otherFile) => file.path.compareTo(otherFile.path)),
  );
}
