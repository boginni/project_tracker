import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/project_task_entity.dart';
import '../../domain/dto/entities/reminder_entity.dart';
import '../dto/models/project_task_model.dart';
import '../dto/models/reminder_model.dart';
import '../formats/json_object_format.dart';

class ProjectActivityDatasource {
  final String trackerDirectory;

  const ProjectActivityDatasource(this.trackerDirectory);

  Directory _workspaceDirectory(String projectName) => Directory(
    p.normalize(p.absolute(p.join(trackerDirectory, 'projects', projectName))),
  );

  File _goalsFile(String projectName) =>
      File(p.join(_workspaceDirectory(projectName).path, 'goals.md'));

  File _remindersFile(String projectName) =>
      File(p.join(_workspaceDirectory(projectName).path, 'reminders.json'));

  Directory _tasksDirectory(String projectName) =>
      Directory(p.join(_workspaceDirectory(projectName).path, 'tasks'));

  String goalsFilePath(String projectName) => _goalsFile(projectName).path;

  String taskFilePath(String projectName, String taskId) =>
      p.join(_tasksDirectory(projectName).path, '$taskId.json');

  Future<String> getGoals(String projectName) async {
    final file = _goalsFile(projectName);

    return (await file.exists()) ? (await file.readAsString()) : '';
  }

  Future<void> saveGoals(String projectName, String goals) async {
    final file = _goalsFile(projectName);

    await file.parent.create(recursive: true);
    await file.writeAsString(goals.trim().isEmpty ? '' : '${goals.trim()}\n');
  }

  Future<List<ReminderEntity>> getReminders(String projectName) async {
    final json = await _readJson(_remindersFile(projectName));
    final reminders = json?['reminders'];

    if (reminders is! List<dynamic>) {
      return [];
    }

    return [
      for (final reminder in reminders.whereType<Map<String, dynamic>>())
        ReminderModel.fromJson(reminder),
    ];
  }

  Future<void> saveReminders(
    String projectName,
    List<ReminderEntity> reminders,
  ) async {
    await _writeJson(_remindersFile(projectName), {
      'reminders': [
        for (final reminder in reminders) ReminderModel.toJson(reminder),
      ],
    });
  }

  Future<List<ProjectTaskEntity>> getTasks(String projectName) async {
    final directory = _tasksDirectory(projectName);

    if (await directory.exists() == false) {
      return [];
    }

    final files =
        (await directory.list().toList())
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final file in files)
        if (await _readJson(file) case final json?)
          ProjectTaskModel.fromJson(
            json,
            fallbackId: p.basenameWithoutExtension(file.path),
            filePath: file.path,
          ),
    ];
  }

  Future<void> saveTask(String projectName, ProjectTaskEntity task) async {
    await _writeJson(
      File(taskFilePath(projectName, task.id)),
      ProjectTaskModel.toJson(task),
    );
  }

  Future<void> deleteTask(String projectName, String taskId) async {
    final file = File(taskFilePath(projectName, taskId));

    if (await file.exists()) {
      await file.delete();
    }
  }

  String newSessionId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<Map<String, dynamic>?> _readJson(File file) async {
    if (await file.exists() == false) {
      return null;
    }

    return const JsonObjectFormat().tryRead(await file.readAsString());
  }

  Future<void> _writeJson(File file, Map<String, dynamic> json) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonObjectFormat().write(json));
  }
}
