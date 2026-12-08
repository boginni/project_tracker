import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/project_task_entity.dart';
import '../../domain/dto/entities/reminder_entity.dart';
import '../dto/models/project_task_model.dart';
import '../dto/models/reminder_model.dart';

class ProjectWorkspaceDatasource {
  final String trackerDirectory;

  const ProjectWorkspaceDatasource(this.trackerDirectory);

  Directory _directory(String projectName) => Directory(
    p.normalize(p.absolute(p.join(trackerDirectory, 'projects', projectName))),
  );

  File _goalsFile(String projectName) =>
      File(p.join(_directory(projectName).path, 'goals.md'));

  File _remindersFile(String projectName) =>
      File(p.join(_directory(projectName).path, 'reminders.json'));

  Directory _tasksDirectory(String projectName) =>
      Directory(p.join(_directory(projectName).path, 'tasks'));

  String goalsFilePath(String projectName) => _goalsFile(projectName).path;

  String taskFilePath(String projectName, String taskId) =>
      p.join(_tasksDirectory(projectName).path, '$taskId.json');

  Future<String> getGoals(String projectName) async {
    final file = _goalsFile(projectName);

    return file.existsSync() ? file.readAsStringSync() : '';
  }

  Future<void> saveGoals(String projectName, String goals) async {
    final file = _goalsFile(projectName);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(goals.trim().isEmpty ? '' : '${goals.trim()}\n');
  }

  Future<List<ReminderEntity>> getReminders(String projectName) async {
    final json = _readJson(_remindersFile(projectName));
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
    _writeJson(_remindersFile(projectName), {
      'reminders': [
        for (final reminder in reminders) ReminderModel.toJson(reminder),
      ],
    });
  }

  Future<List<ProjectTaskEntity>> getTasks(String projectName) async {
    final directory = _tasksDirectory(projectName);

    if (!directory.existsSync()) {
      return [];
    }

    final files =
        directory
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final file in files)
        if (_readJson(file) case final json?)
          ProjectTaskModel.fromJson(
            json,
            fallbackId: p.basenameWithoutExtension(file.path),
            filePath: file.path,
          ),
    ];
  }

  Future<void> saveTask(String projectName, ProjectTaskEntity task) async {
    _writeJson(
      File(taskFilePath(projectName, task.id)),
      ProjectTaskModel.toJson(task),
    );
  }

  Future<void> deleteTask(String projectName, String taskId) async {
    final file = File(taskFilePath(projectName, taskId));

    if (file.existsSync()) {
      file.deleteSync();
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

  Map<String, dynamic>? _readJson(File file) {
    if (!file.existsSync()) {
      return null;
    }

    try {
      final json = jsonDecode(file.readAsStringSync());

      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }

  void _writeJson(File file, Map<String, dynamic> json) {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
  }
}
