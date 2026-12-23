import 'dart:typed_data';

/// What tells one project apart at a glance: its name, icon and description.
/// A group opened as a project is its folder in `tracker/groups/`, with its
/// members' folders in [memberPaths].
class ProjectIdentityEntity {
  final String name;
  final String path;
  final String description;
  final Uint8List? icon;
  final List<String> memberPaths;

  const ProjectIdentityEntity({
    required this.name,
    required this.path,
    this.description = '',
    this.icon,
    this.memberPaths = const [],
  });

  bool get isGroup => memberPaths.isNotEmpty;

  bool contains(String directory) =>
      directory == path || directory.startsWith('$path/');
}
