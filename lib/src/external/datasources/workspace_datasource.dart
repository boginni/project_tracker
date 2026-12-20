import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/entities/workspace_story_entity.dart';
import '../../domain/dto/entities/workspace_task_entity.dart';
import '../../domain/dto/enums/workspace_role_enum.dart';
import '../dto/models/workspace_model.dart';
import '../dto/models/workspace_story_model.dart';
import '../dto/models/workspace_task_model.dart';
import '../formats/json_object_format.dart';
import '../formats/tracker_id_format.dart';

/// `tracker/workspaces/`: workspaces, their stories and the stories' tasks.
class WorkspaceDatasource {
  final String trackerDirectory;

  const WorkspaceDatasource(this.trackerDirectory);

  String get directory => p.join(trackerDirectory, 'workspaces');

  String procedurePath(WorkspaceRoleEnum role) => p.join(
    directory,
    switch (role) {
      WorkspaceRoleEnum.productOwner => 'PRODUCT_OWNER.md',
      WorkspaceRoleEnum.techLead => 'TECH_LEAD.md',
      WorkspaceRoleEnum.developer => 'DEVELOPER.md',
    },
  );

  Future<List<WorkspaceEntity>> getWorkspaces() async {
    final root = Directory(directory);

    if (await root.exists() == false) {
      return const [];
    }

    final folders = (await root.list().toList()).whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final folder in folders)
        ?await getWorkspace(p.basename(folder.path)),
    ];
  }

  Future<WorkspaceEntity?> getWorkspace(String id) async {
    final folder = p.join(directory, id);
    final json = await _readJson(p.join(folder, 'workspace.json'));

    return json == null
        ? null
        : const WorkspaceModel().fromJson(json, id: id, directory: folder);
  }

  String _storiesDirectory(WorkspaceEntity workspace) =>
      p.join(workspace.directory, 'stories');

  Future<List<WorkspaceStoryEntity>> getStories(
    WorkspaceEntity workspace,
  ) async {
    final root = Directory(_storiesDirectory(workspace));

    if (await root.exists() == false) {
      return const [];
    }

    final folders = (await root.list().toList()).whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final folder in folders)
        ?await getStory(workspace, p.basename(folder.path)),
    ];
  }

  Future<WorkspaceStoryEntity?> getStory(
    WorkspaceEntity workspace,
    String id,
  ) async {
    final folder = p.join(_storiesDirectory(workspace), id);
    final json = await _readJson(p.join(folder, 'story.json'));

    if (json == null) {
      return null;
    }

    return const WorkspaceStoryModel().fromJson(
      json,
      id: id,
      directory: folder,
      storyMarkdown: await _readText(p.join(folder, 'story.md')),
      planMarkdown: await _readText(p.join(folder, 'plan.md')),
      tasks: await _getTasks(p.join(folder, 'tasks')),
    );
  }

  Future<List<WorkspaceTaskEntity>> _getTasks(String folder) async {
    final root = Directory(folder);

    if (await root.exists() == false) {
      return const [];
    }

    final files =
        (await root.list().toList())
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final file in files)
        if (await _readJson(file.path) case final json?)
          const WorkspaceTaskModel().fromJson(
            json,
            id: p.basenameWithoutExtension(file.path),
            filePath: file.path,
          ),
    ];
  }

  Future<String> createStory(
    WorkspaceEntity workspace, {
    required String title,
    required String request,
  }) async {
    final root = Directory(_storiesDirectory(workspace));
    final usedIds = await root.exists()
        ? [
            for (final folder
                in (await root.list().toList()).whereType<Directory>())
              p.basename(folder.path),
          ]
        : const <String>[];
    const ids = TrackerIdFormat();
    final id = ids.next(usedIds, ids.slug(title, fallback: 'story'));
    final now = DateTime.now().toIso8601String();

    await _writeJson(p.join(root.path, id, 'story.json'), {
      'title': title.trim(),
      'request': request.trim(),
      'stage': WorkspaceStoryModel.stageNames.values.first,
      'createdAt': now,
      'updatedAt': now,
    });

    return id;
  }

  Future<void> updateStory(
    WorkspaceStoryEntity story,
    Map<String, Object?> changes,
  ) => _updateJson(story.jsonPath, changes);

  Future<void> updateTask(
    WorkspaceTaskEntity task,
    Map<String, Object?> changes,
  ) => _updateJson(task.filePath, changes);

  Future<void> _updateJson(String path, Map<String, Object?> changes) async {
    await _writeJson(path, {
      ...?await _readJson(path),
      ...changes,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, dynamic>?> _readJson(String path) async {
    final file = File(path);

    if (await file.exists() == false) {
      return null;
    }

    return const JsonObjectFormat().tryRead(await file.readAsString());
  }

  Future<String> _readText(String path) async {
    final file = File(path);

    return await file.exists() ? file.readAsString() : '';
  }

  Future<void> _writeJson(String path, Map<String, dynamic> json) async {
    final file = File(path);

    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonObjectFormat().write(json));
  }
}
