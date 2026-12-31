import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/app_folders_entity.dart';

class AppFoldersDatasource {
  const AppFoldersDatasource({
    required this.startFolders,
    required this.fallbackTrackerDirectory,
  });

  final List<String> startFolders;
  final String fallbackTrackerDirectory;

  /// Returns the chosen folders, with defaults for those not chosen.
  Future<AppFoldersEntity> resolve({
    String? chosenTrackerDirectory,
    String? chosenProjectsDirectory,
  }) async {
    final trackerDirectory =
        chosenTrackerDirectory ??
        await _findTracker() ??
        fallbackTrackerDirectory;

    return AppFoldersEntity(
      trackerDirectory: trackerDirectory,
      projectsDirectory:
          chosenProjectsDirectory ?? p.dirname(p.dirname(trackerDirectory)),
      chosenTrackerDirectory: chosenTrackerDirectory,
      chosenProjectsDirectory: chosenProjectsDirectory,
    );
  }

  /// Returns the `tracker/` of [folder], or null when it has none.
  Future<String?> trackerInside(String folder) async {
    final trackerDirectory = p.join(folder, 'tracker');
    final hasLedger = await File(
      p.join(trackerDirectory, 'projects.json'),
    ).exists();

    return hasLedger ? trackerDirectory : null;
  }

  Future<String?> _findTracker() async {
    for (final startFolder in startFolders) {
      var folder = p.normalize(p.absolute(startFolder));

      while (true) {
        final trackerDirectory = await trackerInside(folder);

        if (trackerDirectory != null) {
          return trackerDirectory;
        }

        final parent = p.dirname(folder);

        if (parent == folder) {
          break;
        }

        folder = parent;
      }
    }

    return null;
  }
}
