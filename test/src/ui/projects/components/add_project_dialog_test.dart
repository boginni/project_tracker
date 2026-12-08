import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/dto/params/add_project_params_entity.dart';
import 'package:project_tracker/src/domain/repositories/harness_layer_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_git_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_repository.dart';
import 'package:project_tracker/src/domain/repositories/project_run_repository.dart';
import 'package:project_tracker/src/ui/projects/components/add_project_dialog.dart';
import 'package:project_tracker/src/ui/projects/controllers/add_project_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/commit_review_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/new_project_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_controller.dart';
import 'package:project_tracker/src/ui/projects/controllers/projects_store.dart';
import 'package:project_tracker/src/ui/projects/controllers/quick_commit_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockHarnessLayerRepository extends Mock
    implements HarnessLayerRepository {}

class _MockProjectGitRepository extends Mock implements ProjectGitRepository {}

class _MockProjectRunRepository extends Mock implements ProjectRunRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AddProjectParamsEntity(path: ''));
  });

  Future<(ProjectsController, _MockProjectRepository)> pumpDialog(
    WidgetTester tester,
    AddProjectStore store,
  ) async {
    final repository = _MockProjectRepository();
    final controller = ProjectsController(
      repository,
      _MockHarnessLayerRepository(),
      _MockProjectGitRepository(),
      _MockProjectRunRepository(),
      store: ProjectsStore(),
      addProjectStore: store,
      newProjectStore: NewProjectStore(),
      quickCommitStore: QuickCommitStore(),
      commitReviewStore: CommitReviewStore(),
      terminalController: _MockTerminalController(),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(
          body: AddProjectDialog(
            store: store,
            onSubmit: controller.addProject,
          ),
        ),
      ),
    );

    return (controller, repository);
  }

  testWidgets(
    'given an empty path when submitting then the repository is not called',
    (tester) async {
      final store = AddProjectStore();
      final (_, repository) = await pumpDialog(tester, store);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      verifyNever(() => repository.addProject(any()));
      expect(store.isSubmitting, isFalse);
      expect(store.isAdded, isFalse);
    },
  );

  testWidgets(
    'given a typed path when the dialog is rebuilt then the text survives in the store',
    (tester) async {
      final store = AddProjectStore();
      await pumpDialog(tester, store);

      await tester.enterText(find.byType(TextFormField), '/p/app');
      await tester.pumpWidget(const SizedBox());
      await pumpDialog(tester, store);

      expect(store.pathController.text, '/p/app');
      expect(find.text('/p/app'), findsOneWidget);
    },
  );

  testWidgets(
    'given a typed path when submitting then the controller sends it from the store',
    (tester) async {
      final store = AddProjectStore();
      final (_, repository) = await pumpDialog(tester, store);
      when(() => repository.addProject(any())).thenAnswer(
        (_) async => const Result.success(
          TrackedProjectEntity(name: 'app', path: '/p/app'),
        ),
      );
      when(repository.getProjectOverviews).thenAnswer(
        (_) async => const Result.success([]),
      );

      await tester.enterText(find.byType(TextFormField), '/p/app');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      final params =
          verify(() => repository.addProject(captureAny())).captured.single
              as AddProjectParamsEntity;
      expect(params.path, '/p/app');
      expect(store.isAdded, isTrue);
    },
  );
}
