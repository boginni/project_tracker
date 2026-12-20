import 'dart:typed_data';

/// What tells one project apart at a glance: its name, icon and description.
class ProjectIdentityEntity {
  final String name;
  final String path;
  final String description;
  final Uint8List? icon;

  const ProjectIdentityEntity({
    required this.name,
    required this.path,
    this.description = '',
    this.icon,
  });

  bool contains(String directory) =>
      directory == path || directory.startsWith('$path/');
}
