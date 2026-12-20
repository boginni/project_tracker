import 'dart:typed_data';

import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:flutter/material.dart';

/// Shows a Flutter project's own icon on its folder, or Flutter's logo when it
/// has none.
class FlutterProjectIconPlugin extends FilePickerPlugin {
  FlutterProjectIconPlugin({
    required this.isFlutterProject,
    required this.readIcon,
  });

  final Future<bool> Function(String path) isFlutterProject;
  final Future<Uint8List?> Function(String path) readIcon;

  static const double _size = 24;

  final Map<String, Uint8List?> _icons = {};

  @override
  Future<void> folderShown(List<FileEntryEntity> entries) async {
    await Future.wait([
      for (final fileEntry in entries)
        if (fileEntry.isFolder && _icons.containsKey(fileEntry.path) == false)
          _loadIcon(fileEntry.path),
    ]);
  }

  @override
  Widget? icon(BuildContext context, FileEntryEntity entry) {
    if (_icons.containsKey(entry.path) == false) {
      return null;
    }

    return switch (_icons[entry.path]) {
      null => const FlutterLogo(size: _size),
      final bytes => Image.memory(
        bytes,
        width: _size,
        height: _size,
        errorBuilder: (context, error, stack) {
          return const FlutterLogo(size: _size);
        },
      ),
    };
  }

  @override
  void closed() => _icons.clear();

  Future<void> _loadIcon(String path) async {
    try {
      if (await isFlutterProject(path)) {
        _icons[path] = await readIcon(path);
      }
    } catch (error) {
      debugPrint('$path shows no icon: $error');
    }
  }
}
