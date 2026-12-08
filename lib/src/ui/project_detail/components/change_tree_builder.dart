import '../../../domain/dto/entities/harness_file_diff_entity.dart';

class ChangeFolderNode {
  final String name;
  final String path;
  final List<ChangeFolderNode> folders;
  final List<HarnessFileDiffEntity> files;

  const ChangeFolderNode({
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

class ChangeTreeBuilder {
  const ChangeTreeBuilder();

  ChangeFolderNode build(List<HarnessFileDiffEntity> diffs) {
    final root = _MutableFolder('', '');

    for (final diff in diffs) {
      final segments = diff.path.split('/');
      var folder = root;

      for (final segment in segments.take(segments.length - 1)) {
        folder = folder.folders.putIfAbsent(
          segment,
          () => _MutableFolder(
            segment,
            folder.path.isEmpty ? segment : '${folder.path}/$segment',
          ),
        );
      }

      folder.files.add(diff);
    }

    return _freeze(root);
  }

  ChangeFolderNode _freeze(_MutableFolder folder) {
    var current = folder;
    final names = [folder.name];

    while (current.path.isNotEmpty &&
        current.files.isEmpty &&
        current.folders.length == 1) {
      current = current.folders.values.single;
      names.add(current.name);
    }

    final folders = current.folders.values.map(_freeze).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final files = [...current.files]..sort((a, b) => a.path.compareTo(b.path));

    return ChangeFolderNode(
      name: names.join('/'),
      path: current.path,
      folders: folders,
      files: files,
    );
  }
}

class _MutableFolder {
  _MutableFolder(this.name, this.path);

  final String name;
  final String path;
  final folders = <String, _MutableFolder>{};
  final files = <HarnessFileDiffEntity>[];
}
