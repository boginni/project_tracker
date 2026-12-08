import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_task_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/task_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/add_task_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/background_runner.dart';
import 'package:project_tracker/src/external/datasources/claude_datasource.dart';
import 'package:project_tracker/src/external/datasources/git_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_workspace_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_workspace_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

class _MockWorkspaceDatasource extends Mock
    implements ProjectWorkspaceDatasource {}

class _MockGitDatasource extends Mock implements GitDatasource {}

class _MockClaudeDatasource extends Mock implements ClaudeDatasource {}

void main() {
  late _MockTrackerDatasource tracker;
  late _MockWorkspaceDatasource workspace;
  late ProjectWorkspaceRepositoryImpl repository;

  ProjectTaskEntity task(String id, {TaskStatusEnum? status}) =>
      ProjectTaskEntity(
        id: id,
        title: id,
        filePath: '/t/$id.json',
        status: status ?? TaskStatusEnum.todo,
      );

  setUpAll(() => registerFallbackValue(task('x')));

  setUp(() {
    tracker = _MockTrackerDatasource();
    workspace = _MockWorkspaceDatasource();
    repository = ProjectWorkspaceRepositoryImpl(
      tracker,
      workspace,
      _MockGitDatasource(),
      _MockClaudeDatasource(),
      const _InlineRunner(),
    );
    when(() => workspace.saveTask(any(), any())).thenAnswer((_) async {});
    when(
      () => workspace.taskFilePath(any(), any()),
    ).thenAnswer(
      (invocation) => '/t/${invocation.positionalArguments[1]}.json',
    );
  });

  test(
    'given tasks up to 0007 when adding one then it gets the next number and a slug',
    () async {
      when(
        () => workspace.getTasks('app'),
      ).thenAnswer((_) async => [task('0002-a'), task('0007-b')]);

      final result = await repository.addTask(
        const AddTaskParamsEntity(
          projectName: 'app',
          title: ' Fix the Tuner! ',
        ),
      );

      expect(result.success.id, '0008-fix-the-tuner');
      expect(result.success.title, 'Fix the Tuner!');
      expect(result.success.status, TaskStatusEnum.todo);
      verify(() => workspace.saveTask('app', any())).called(1);
    },
  );

  test(
    'given a task to do when starting it then it runs with a new session id',
    () async {
      when(
        () => workspace.getTasks('app'),
      ).thenAnswer((_) async => [task('0001-a')]);
      when(() => workspace.newSessionId()).thenReturn('session-1');

      final result = await repository.startTask('app', '0001-a');

      expect(result.success.status, TaskStatusEnum.running);
      expect(result.success.sessionId, 'session-1');
    },
  );

  test('given an unknown task when starting then it fails', () async {
    when(() => workspace.getTasks('app')).thenAnswer((_) async => []);

    final result = await repository.startTask('app', 'ghost');

    expect(result.failure, isA<TaskNotFoundFailure>());
  });

  test('given an untracked project when loading then it fails', () async {
    when(() => tracker.getProjects()).thenAnswer(
      (_) async => const [TrackedProjectEntity(name: 'other', path: '/p/o')],
    );

    final result = await repository.getWorkspace('app');

    expect(result.failure, isA<ProjectNotFoundFailure>());
  });
}

class _InlineRunner implements BackgroundRunner {
  const _InlineRunner();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
