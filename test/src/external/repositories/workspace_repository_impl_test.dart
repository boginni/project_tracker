import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/enums/story_stage_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/workspace_column_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/workspace_role_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/workspace_task_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/add_story_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/story_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/task_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/agent_session_datasource.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/workspace_board_datasource.dart';
import 'package:project_tracker/src/external/datasources/workspace_datasource.dart';
import 'package:project_tracker/src/external/repositories/workspace_repository_impl.dart';

void main() {
  late Directory root;
  late WorkspaceRepositoryImpl repository;
  late String workspaceDirectory;

  Future<void> writeJson(String path, Map<String, Object?> json) async {
    final file = File(path);

    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(json));
  }

  Future<Map<String, dynamic>> readJson(String path) async =>
      jsonDecode(await File(path).readAsString()) as Map<String, dynamic>;

  String storyJson(String storyId) =>
      p.join(workspaceDirectory, 'stories', storyId, 'story.json');

  Future<void> setStage(String storyId, String stage) async {
    await writeJson(storyJson(storyId), {
      ...await readJson(storyJson(storyId)),
      'stage': stage,
    });
  }

  Future<void> writeTask(
    String storyId,
    String taskId, {
    required String project,
    List<String> dependsOn = const [],
    String status = 'todo',
  }) => writeJson(
    p.join(workspaceDirectory, 'stories', storyId, 'tasks', '$taskId.json'),
    {
      'project': project,
      'title': taskId,
      'instructions': 'Do $taskId',
      'dependsOn': dependsOn,
      'status': status,
    },
  );

  Future<String> addStory() async {
    final result = await repository.addStory(
      const AddStoryParamsEntity(
        workspaceId: 'lab',
        title: 'Complete todos',
        request: 'Let me tick todos off.',
      ),
    );

    return result.success.id;
  }

  StoryParamsEntity story(String id, {String message = ''}) =>
      StoryParamsEntity(workspaceId: 'lab', storyId: id, message: message);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('workspaces');
    workspaceDirectory = p.join(root.path, 'tracker', 'workspaces', 'lab');
    await writeJson(p.join(workspaceDirectory, 'workspace.json'), {
      'name': 'Lab',
      'developerContext': 'brief',
      'projects': [
        {'name': 'server', 'path': '/p/server'},
        {'name': 'app', 'path': '/p/app'},
      ],
    });

    final workspaces = WorkspaceDatasource(p.join(root.path, 'tracker'));
    final sessions = AgentSessionDatasource(p.join(root.path, 'claude'));

    repository = WorkspaceRepositoryImpl(
      workspaces,
      WorkspaceBoardDatasource(
        workspaces,
        sessions,
        const _InlineIsolateDatasource(),
      ),
      sessions,
    );
  });

  tearDown(() => root.delete(recursive: true));

  test(
    'given a new story when sending it to the PO then it is refining with a new PO session briefed on the procedure',
    () async {
      final id = await addStory();

      expect(id, '0001-complete-todos');

      final agent = (await repository.startRefinement(story(id))).success;
      final json = await readJson(storyJson(id));

      expect(json['stage'], 'refining');
      expect(json['productOwnerSessionId'], agent.brief.sessionId);
      expect(agent.role, WorkspaceRoleEnum.productOwner);
      expect(agent.resumeSessionId, isNull);
      expect(agent.brief.workingDirectory, workspaceDirectory);
      expect(agent.brief.addDirectories, ['/p/server', '/p/app']);
      expect(agent.brief.filesToldToRead.first, endsWith('PRODUCT_OWNER.md'));
      expect(agent.brief.prompt, contains('"stage" to "story_review"'));
    },
  );

  test(
    'given a story under review when the user asks for changes then the same PO session is restored with the feedback',
    () async {
      final id = await addStory();
      final first = (await repository.startRefinement(story(id))).success;
      await setStage(id, 'story_review');

      final restored = (await repository.requestStoryChanges(
        story(id, message: 'Undo must be possible.'),
      )).success;
      final json = await readJson(storyJson(id));

      expect(restored.resumeSessionId, first.brief.sessionId);
      expect(restored.brief.prompt, contains('Undo must be possible.'));
      expect(json['stage'], 'refining');
      expect(json['feedback'], 'Undo must be possible.');
      expect(json['productOwnerSessionId'], first.brief.sessionId);
    },
  );

  test(
    'given a story in the backlog when approving it then nothing starts',
    () async {
      final id = await addStory();

      final result = await repository.approveStory(story(id));

      expect(result.failure, isA<StoryStepFailure>());
      expect((await readJson(storyJson(id)))['stage'], 'backlog');
    },
  );

  test(
    'given an approved plan when dispatching then only tasks without unfinished dependencies start, once',
    () async {
      final id = await addStory();
      await setStage(id, 'plan_review');
      await writeTask(id, '0001-server-api', project: 'server');
      await writeTask(
        id,
        '0002-app-screen',
        project: 'app',
        dependsOn: ['0001-server-api'],
      );

      expect((await repository.approvePlan(story(id))).isSuccess, isTrue);

      final started = (await repository.startReadyTasks()).success;

      expect(started.map((agent) => agent.brief.workingDirectory), [
        '/p/server',
      ]);
      expect(started.single.brief.addDirectories, [
        p.join(workspaceDirectory, 'stories', id, 'tasks'),
      ]);
      expect(started.single.brief.prompt, isNot(contains('GOALS.md')));
      expect((await repository.startReadyTasks()).success, isEmpty);

      await writeTask(
        id,
        '0001-server-api',
        project: 'server',
        status: 'to_test',
      );

      final next = (await repository.startReadyTasks()).success;

      expect(next.map((agent) => agent.brief.workingDirectory), ['/p/app']);
    },
  );

  test(
    'given more ready tasks than the limit when dispatching then only the limit starts',
    () async {
      final id = await addStory();
      await setStage(id, 'building');
      for (var index = 1; index <= maxRunningTasks + 2; index++) {
        await writeTask(id, '000$index-server-part', project: 'server');
      }

      expect(
        (await repository.startReadyTasks()).success,
        hasLength(maxRunningTasks),
      );
    },
  );

  test(
    'given a blocked task when the user answers then its developer session is restored with the answer',
    () async {
      final id = await addStory();
      await setStage(id, 'building');
      await writeTask(id, '0001-server-api', project: 'server');
      final started = (await repository.startReadyTasks()).success.single;
      final taskPath = p.join(
        workspaceDirectory,
        'stories',
        id,
        'tasks',
        '0001-server-api.json',
      );
      await writeJson(taskPath, {
        ...await readJson(taskPath),
        'status': 'blocked',
        'needs': 'Which port?',
      });

      final restored = (await repository.answerTask(
        TaskParamsEntity(
          workspaceId: 'lab',
          storyId: id,
          taskId: '0001-server-api',
          message: 'Port 8080.',
        ),
      )).success;
      final task = await readJson(taskPath);

      expect(restored.resumeSessionId, started.brief.sessionId);
      expect(restored.brief.prompt, contains('Port 8080.'));
      expect(task['status'], 'running');
      expect(task['needs'], '');
    },
  );

  test(
    'given every task ready to test when reading the board then the story is in To test, and done once completed',
    () async {
      final id = await addStory();
      await setStage(id, 'building');
      await writeTask(
        id,
        '0001-server-api',
        project: 'server',
        status: 'to_test',
      );

      final board = (await repository.getBoard('lab')).success;

      expect(board.stories.single.column, WorkspaceColumnEnum.toTest);
      expect(board.stories.single.needsUser, isTrue);

      await repository.completeStory(story(id));
      final detail = (await repository.getStory(story(id))).success;

      expect(detail.story.stage, StoryStageEnum.done);
      expect(detail.story.tasks.single.status, WorkspaceTaskStatusEnum.done);
    },
  );
}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
