import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/agent_brief_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/story_detail_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/workspace_agent_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/workspace_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/workspace_story_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/story_stage_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/workspace_role_enum.dart';
import 'package:project_tracker/src/domain/dto/params/story_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/domain/repositories/workspace_repository.dart';
import 'package:project_tracker/src/ui/story_detail/controllers/story_detail_controller.dart';
import 'package:project_tracker/src/ui/story_detail/controllers/story_detail_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

void main() {
  late _MockWorkspaceRepository repository;
  late _MockTerminalController terminal;
  late StoryDetailStore store;
  late StoryDetailController controller;

  const agent = WorkspaceAgentEntity(
    role: WorkspaceRoleEnum.productOwner,
    name: 'Lab · PO · Complete todos',
    resumeSessionId: 'po-1',
    brief: AgentBriefEntity(
      workingDirectory: '/t/workspaces/lab',
      addDirectories: ['/p/server'],
      prompt: 'The user answered',
    ),
  );

  setUpAll(
    () => registerFallbackValue(
      const StoryParamsEntity(workspaceId: '', storyId: ''),
    ),
  );

  setUp(() {
    repository = _MockWorkspaceRepository();
    terminal = _MockTerminalController();
    store = StoryDetailStore();
    controller = StoryDetailController(
      repository,
      _MockDesktopRepository(),
      _MockTrackerWatchRepository(),
      workspaceId: 'lab',
      id: '0001-complete-todos',
      store: store,
      terminalController: terminal,
    );
    when(() => repository.getStory(any())).thenAnswer(
      (_) async => const Result.success(
        StoryDetailEntity(
          workspace: WorkspaceEntity(id: 'lab', name: 'Lab', directory: '/t'),
          story: WorkspaceStoryEntity(
            id: '0001-complete-todos',
            title: 'Complete todos',
            directory: '/t/stories/0001',
            stage: StoryStageEnum.refining,
          ),
        ),
      ),
    );
    when(
      () => terminal.openClaude(
        title: any(named: 'title'),
        workingDirectory: any(named: 'workingDirectory'),
        addDirectories: any(named: 'addDirectories'),
        prompt: any(named: 'prompt'),
        sessionId: any(named: 'sessionId'),
        resumeSessionId: any(named: 'resumeSessionId'),
      ),
    ).thenAnswer((_) async {});
  });

  test(
    'given feedback when requesting story changes then the feedback goes out and the PO is restored in its session',
    () async {
      when(
        () => repository.requestStoryChanges(any()),
      ).thenAnswer((_) async => const Result.success(agent));
      store.messageController.text = '  Undo must be possible.  ';

      await controller.requestStoryChanges();

      final params =
          verify(
                () => repository.requestStoryChanges(captureAny()),
              ).captured.single
              as StoryParamsEntity;

      expect(params.message, 'Undo must be possible.');
      verify(
        () => terminal.openClaude(
          title: 'Lab · PO · Complete todos',
          workingDirectory: '/t/workspaces/lab',
          addDirectories: ['/p/server'],
          prompt: 'The user answered',
          resumeSessionId: 'po-1',
        ),
      ).called(1);
      expect(store.messageController.text, isEmpty);
      expect(store.state, isA<StoryDetailStoreSuccessState>());
    },
  );

  test(
    'given no feedback when requesting changes then nothing is sent',
    () async {
      await controller.requestStoryChanges();

      verifyNever(() => repository.requestStoryChanges(any()));
    },
  );
}
