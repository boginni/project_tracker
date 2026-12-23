import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/run_option_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/run_option_files_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/run_option_kind_enum.dart';
import 'package:project_tracker/src/domain/repositories/project_run_repository.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/run_options_editor_controller.dart';

class _MockRunRepository extends Mock implements ProjectRunRepository {}

void main() {
  late _MockRunRepository runRepository;
  late OpenProjectStore card;
  late RunOptionsEditorController controller;

  const server = RunOptionEntity(
    name: 'Server',
    kind: RunOptionKindEnum.dart,
    entryPoint: 'bin/server.dart',
  );

  setUpAll(() => registerFallbackValue(<RunOptionEntity>[]));

  setUp(() {
    runRepository = _MockRunRepository();
    card = OpenProjectStore(
      project: const ProjectIdentityEntity(name: 'app', path: '/p/app'),
    )..runOptions = const [server];
    controller = RunOptionsEditorController(runRepository, card: card);
    when(() => runRepository.getRunOptionFiles('app')).thenAnswer(
      (invocation) async => const Result.success(
        RunOptionFilesEntity(
          dartFiles: ['bin/server.dart', 'lib/main.dart', 'lib/main_dev.dart'],
          envFiles: ['.env', 'prod.env'],
        ),
      ),
    );
    when(
      () => runRepository.setRunOptions('app', any()),
    ).thenAnswer((invocation) async => const Result.success(null));
  });

  test(
    'given a project with a Dart server option '
    'when a Flutter option is added '
    'then it points at the first lib entry point and .env, and is chosen',
    () async {
      await controller.open();

      controller.add(RunOptionKindEnum.flutter, defaultName: 'Flutter');

      final store = card.runOptionsEditor;

      expect(store.selectedOption?.name, 'Flutter');
      expect(store.entryPointController.text, 'lib/main.dart');
      expect(store.envFileController.text, '.env');
      expect(store.hasChanges, isTrue);
    },
  );

  test(
    'given an option being edited '
    'when another is chosen and the options are saved '
    'then the edit is kept and saved, and the card shows it',
    () async {
      await controller.open();
      controller.add(RunOptionKindEnum.shell, defaultName: 'Shell command');
      card.runOptionsEditor.commandController.text = 'make serve';
      controller.select(0);
      card.runOptionsEditor.argumentsController.text = '--port 9000';

      await controller.save();

      expect(card.runOptions?.map((option) => option.name), [
        'Server',
        'Shell command',
      ]);
      expect(card.runOptions?.first.arguments, '--port 9000');
      expect(card.runOptions?.last.command, 'make serve');
      expect(card.runOptionsEditor.hasChanges, isFalse);
    },
  );

  test(
    'given an opened editor '
    'when a field is typed and then typed back '
    'then there are changes only while it differs',
    () async {
      await controller.open();
      final store = card.runOptionsEditor;
      final arguments = store.argumentsController.text;

      expect(store.hasChanges, isFalse);

      store.argumentsController.text = '--port 9000';
      expect(store.hasChanges, isTrue);

      store.argumentsController.text = arguments;
      expect(store.hasChanges, isFalse);
    },
  );

  test(
    'given unsaved edits '
    'when the editor is opened again '
    'then the edits are still there',
    () async {
      await controller.open();
      card.runOptionsEditor.argumentsController.text = '--port 9000';

      await controller.open();

      expect(card.runOptionsEditor.argumentsController.text, '--port 9000');
      expect(card.runOptionsEditor.hasChanges, isTrue);
    },
  );

  test(
    'given two options '
    'when the first is deleted '
    'then the other is chosen',
    () async {
      await controller.open();
      controller.add(RunOptionKindEnum.python, defaultName: 'Python');
      controller.select(0);

      controller.deleteSelected();

      expect(card.runOptionsEditor.selectedOption?.name, 'Python');
      expect(card.runOptionsEditor.options, hasLength(1));
    },
  );

  test(
    'given an option when it is copied then the copy has a free name, sits after it, is chosen and keeps its settings',
    () async {
      await controller.open();

      controller
        ..duplicate(0, copyName: 'Server copy')
        ..duplicate(0, copyName: 'Server copy');

      final store = card.runOptionsEditor;

      expect(store.options.map((option) => option.name), [
        'Server',
        'Server copy 2',
        'Server copy',
      ]);
      expect(store.selectedOption?.entryPoint, 'bin/server.dart');
      expect(store.hasChanges, isTrue);
    },
  );

  test(
    'given runs and a group when a run is moved up then groups stay first and the chosen option stays chosen',
    () async {
      await controller.open();
      controller
        ..add(RunOptionKindEnum.dart, defaultName: 'Worker')
        ..add(RunOptionKindEnum.group, defaultName: 'All');

      controller.reorder(isGroup: false, oldIndex: 1, newIndex: 0);

      final store = card.runOptionsEditor;

      expect(store.options.map((option) => option.name), [
        'All',
        'Worker',
        'Server',
      ]);
      expect(store.selectedOption?.name, 'All');
    },
  );
}
