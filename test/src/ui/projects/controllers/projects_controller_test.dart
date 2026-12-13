import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/git_action_result_entity.dart';
import 'package:project_tracker/src/domain/repositories/desktop_repository.dart';
import 'package:project_tracker/src/domain/repositories/harness_layer_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_git_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_run_repository.dart';
import 'package:project_tracker/src/ui/projects/components/quick_commit_dialog.dart';
import 'package:project_tracker/src/ui/projects/controllers/add_project_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/commit_review_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/new_project_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/project_creation_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/quick_commit_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockLayerRepository extends Mock implements HarnessLayerRepository {}

class _MockGitRepository extends Mock implements ProjectGitRepository {}

class _MockRunRepository extends Mock implements ProjectRunRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

class _MockDesktopRepository extends Mock implements DesktopRepository {}

void main() {
  late _MockProjectRepository repository;
  late _MockGitRepository gitRepository;
  late ProjectsStore store;
  late QuickCommitStore quickCommitStore;
  late ProjectsController controller;

  setUpAll(() => registerFallbackValue(<String, String>{}));

  setUp(() {
    repository = _MockProjectRepository();
    gitRepository = _MockGitRepository();
    store = ProjectsStore();
    quickCommitStore = QuickCommitStore();
    controller = ProjectsController(
      repository,
      gitRepository,
      _MockRunRepository(),
      store: store,
      creationController: ProjectCreationController(
        repository,
        _MockLayerRepository(),
        _MockDesktopRepository(),
        addProjectStore: AddProjectStore(),
        newProjectStore: NewProjectStore(),
      ),
      quickCommitStore: quickCommitStore,
      commitReviewStore: CommitReviewStore(),
      terminalController: _MockTerminalController(),
    );
    when(
      repository.getProjectOverviews,
    ).thenAnswer((_) async => const Result.success([]));
  });

  test(
    'given part of a group selected when toggling the group then all of it is selected, and toggling again clears it',
    () {
      controller.toggleSelection('violin_app');

      controller.toggleGroupSelection(['violin_app', 'vaibe_piano']);
      expect(store.selection, {'violin_app', 'vaibe_piano'});

      controller.toggleGroupSelection(['violin_app', 'vaibe_piano']);
      expect(store.selection, isEmpty);
    },
  );

  test(
    'given a project opened before when opening it again then its detail route is reused',
    () {
      controller.selectProject('violin_app');
      final route = store.detailRoutes['violin_app'];
      controller
        ..selectProject('music_lib')
        ..selectProject('violin_app');

      expect(store.currentProject, 'violin_app');
      expect(store.detailRoutes['violin_app'], same(route));
    },
  );

  testWidgets(
    'given selected projects when committing with one message then every project gets it',
    (tester) async {
      when(() => gitRepository.commitAll(any())).thenAnswer(
        (_) async => const Result.success([
          GitActionResultEntity(projectName: 'a', isSuccess: true, output: ''),
          GitActionResultEntity(projectName: 'b', isSuccess: true, output: ''),
        ]),
      );
      store.selection = {'b', 'a'};
      controller.startQuickCommit();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: QuickCommitDialog(
              store: quickCommitStore,
              onSubmit: controller.quickCommit,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Bump deps');
      await controller.quickCommit();

      verify(
        () => gitRepository.commitAll({'a': 'Bump deps', 'b': 'Bump deps'}),
      ).called(1);
      expect(quickCommitStore.results, hasLength(2));
    },
  );
}
