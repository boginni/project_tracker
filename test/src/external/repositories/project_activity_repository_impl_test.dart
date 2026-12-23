import 'dart:io';
import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/external/datasources/secret_files_datasource.dart';
import 'package:project_tracker/src/domain/dto/entities/project_task_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/task_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/add_task_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_activity_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/datasources/activity_detail_datasource.dart';
import 'package:project_tracker/src/external/datasources/incoming_commits_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_sessions_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_activity_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

class _MockWorkspaceDatasource extends Mock
    implements ProjectActivityDatasource {}

class _MockGitDatasource extends Mock implements GitDatasource {}

class _MockAgentSessions extends Mock implements AgentSessionsRepository {}

class _MockAgentChat extends Mock implements AgentChatRepository {}

class _MockAgentCommand extends Mock implements AgentCommandRepository {}

class _MockAgentRuns extends Mock implements AgentRunsRepository {}

void main() {
  late _MockTrackerDatasource tracker;
  late _MockWorkspaceDatasource workspace;
  late _MockGitDatasource git;
  late _MockAgentSessions claude;
  late ProjectActivityRepositoryImpl repository;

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
    git = _MockGitDatasource();
    claude = _MockAgentSessions();
    repository = ProjectActivityRepositoryImpl(
      tracker,
      workspace,
      ActivityDetailDatasource(
        tracker,
        workspace,
        git,
        const IncomingCommitsDatasource(),
        const SecretFilesDatasource(),
        const _InlineIsolateDatasource(),
      ),
      ProjectSessionsDatasource(
        AgentAdapter(
          provider: const AgentProviderEntity(
            id: 'claude',
            name: 'Claude Code',
            defaultModel: 'm',
          ),
          chat: _MockAgentChat(),
          command: _MockAgentCommand(),
          runs: _MockAgentRuns(),
          sessions: claude,
        ),
        tracker,
        AgentChatHistoryRepositoryImpl(
          AgentChatHistoryDatasource(
            '${Directory.systemTemp.path}/project_activity_test_missing_chats',
          ),
        ),
      ),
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
    when(() => tracker.getProject('app')).thenAnswer((_) async => null);

    final result = await repository.getWorkspace('app');

    expect(result.failure, isA<ProjectNotFoundFailure>());
  });

  test(
    'given saved, named, old and user sessions when loading then agent runs are told apart from conversations',
    () async {
      when(() => tracker.getProject('app')).thenAnswer(
        (_) async => const TrackedProjectEntity(name: 'app', path: '/p/app'),
      );
      when(
        () => tracker.getAgentSessionIds(),
      ).thenAnswer((_) async => {'saved'});
      when(() => git.workingTree('/p/app')).thenAnswer((_) async => null);
      when(() => workspace.getTasks('app')).thenAnswer((_) async => []);
      when(() => workspace.getGoals('app')).thenAnswer((_) async => '');
      when(() => workspace.goalsFilePath('app')).thenReturn('/t/goals.md');
      when(() => workspace.getReminders('app')).thenAnswer((_) async => []);
      when(
        () => claude.liveSessions(),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => claude.conversations(
          '/p/app',
          limit: any(named: 'limit'),
          countsToLimit: any(named: 'countsToLimit'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          AgentConversationEntity(
            workingDirectory: '/p/app',
            sessionId: 'saved',
            firstPrompt: 'x',
          ),
          AgentConversationEntity(
            workingDirectory: '/p/app',
            sessionId: 'named',
            name: '[agent] app · Commit',
          ),
          AgentConversationEntity(
            workingDirectory: '/p/app',
            sessionId: 'old',
            firstPrompt: 'Harness fix from proposal 0002-x. Read it',
          ),
          AgentConversationEntity(
            workingDirectory: '/p/app',
            sessionId: 'mine',
            firstPrompt: 'harness the tuner',
          ),
        ]),
      );

      final sessions = (await repository.getWorkspace('app')).success.sessions;

      expect(
        {for (final session in sessions) session.sessionId: session.isAgentRun},
        {'mine': false, 'saved': true, 'named': true, 'old': true},
      );
      expect(
        sessions.firstWhere((s) => s.sessionId == 'named').title,
        'app · Commit',
      );
    },
  );
}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
