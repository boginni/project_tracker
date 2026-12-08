import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/project_task_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/reminder_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/task_status_enum.dart';
import 'package:project_tracker/src/external/datasources/project_workspace_datasource.dart';

void main() {
  late Directory tracker;
  late ProjectWorkspaceDatasource datasource;

  setUp(() {
    tracker = Directory.systemTemp.createTempSync('workspace_test');
    datasource = ProjectWorkspaceDatasource(tracker.path);
  });

  tearDown(() => tracker.deleteSync(recursive: true));

  test(
    'given saved goals, reminders and a task when reading then they come back',
    () async {
      await datasource.saveGoals('app', '  Ship the tuner  ');
      await datasource.saveReminders('app', [
        ReminderEntity(
          id: 'r1',
          text: 'Test on Android',
          dueAt: DateTime(2026, 12, 8),
        ),
      ]);
      await datasource.saveTask(
        'app',
        ProjectTaskEntity(
          id: '0001-fix',
          title: 'Fix',
          filePath: datasource.taskFilePath('app', '0001-fix'),
          status: TaskStatusEnum.toTest,
          sessionId: 's1',
          howToTest: 'Open the tuner',
        ),
      );

      expect(await datasource.getGoals('app'), 'Ship the tuner\n');
      final reminders = await datasource.getReminders('app');
      expect(reminders.single.dueAt, DateTime(2026, 12, 8));
      final task = (await datasource.getTasks('app')).single;
      expect(task.status, TaskStatusEnum.toTest);
      expect(task.sessionId, 's1');
      expect(task.howToTest, 'Open the tuner');
      expect(
        File(task.filePath).readAsStringSync(),
        contains('"status": "to_test"'),
      );
    },
  );

  test(
    'given a half-written task file when reading then it is skipped',
    () async {
      final file = File(datasource.taskFilePath('app', '0002-x'))
        ..createSync(recursive: true)
        ..writeAsStringSync('{"title": ');

      expect(await datasource.getTasks('app'), isEmpty);
      expect(file.existsSync(), isTrue);
    },
  );

  test('given a new session id when generating then it is a v4 uuid', () {
    expect(
      datasource.newSessionId(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
