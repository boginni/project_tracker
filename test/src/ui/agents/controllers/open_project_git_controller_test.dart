import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_git_controller.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockGitRepository extends Mock implements GitOperationsRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

void main() {
  setUpAll(() {
    registerFallbackValue(<GitRepositoryEntity>[]);
  });

  late _MockGitRepository gitRepository;
  late _MockTerminalController terminalController;
  late OpenProjectGitController controller;

  final music = OpenProjectStore(
    project: const ProjectIdentityEntity(
      name: 'Music',
      path: '/t/groups/music',
      memberPaths: ['/p/tuner', '/p/piano'],
    ),
  );

  setUp(() {
    gitRepository = _MockGitRepository();
    terminalController = _MockTerminalController();
    controller = OpenProjectGitController(
      gitRepository,
      terminalController: terminalController,
      quickCommitController: QuickCommitController(
        gitRepository,
        store: QuickCommitStore(),
      ),
      commitReviewController: CommitReviewController(
        gitRepository,
        store: CommitReviewStore(),
      ),
      pushReviewController: PushReviewController(
        gitRepository,
        store: PushReviewStore(),
      ),
    );
  });

  test('given a project card when its repositories are read then it is the '
      'project itself', () {
    final app = OpenProjectStore(
      project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
    );

    final repositories = controller.repositoriesOf(app);

    expect(repositories.single.name, 'app');
    expect(repositories.single.path, '/p/app');
  });

  test('given a group card when its repositories are read then they are its '
      'members, named after their folders', () {
    final repositories = controller.repositoriesOf(music);

    expect([for (final it in repositories) it.name], ['tuner', 'piano']);
  });

  test('given a group where one member cannot fetch when fetched then only '
      'that member comes back, with git output', () async {
    when(() => gitRepository.fetch(any())).thenAnswer((invocation) async {
      final repositories =
          invocation.positionalArguments.single as List<GitRepositoryEntity>;

      return Result.success([
        GitActionResultEntity(repository: repositories.first, isSuccess: true),
        GitActionResultEntity(
          repository: repositories.last,
          isSuccess: false,
          output: 'no such remote',
        ),
      ]);
    });

    final failed = await controller.fetch(music);

    expect(failed.single.repository.name, 'piano');
    expect(failed.single.output, 'no such remote');
  });

  test('given a group card when the agent commits then one agent opens per '
      'member', () async {
    when(
      () => terminalController.openAgentTerminal(
        title: any(named: 'title'),
        workingDirectory: any(named: 'workingDirectory'),
        prompt: any(named: 'prompt'),
      ),
    ).thenAnswer((_) async {});

    await controller.commitWithAgent(music, title: 'Commit');

    verify(
      () => terminalController.openAgentTerminal(
        title: 'tuner · Commit',
        workingDirectory: '/p/tuner',
        prompt: any(named: 'prompt'),
      ),
    ).called(1);
    verify(
      () => terminalController.openAgentTerminal(
        title: 'piano · Commit',
        workingDirectory: '/p/piano',
        prompt: any(named: 'prompt'),
      ),
    ).called(1);
  });
}
