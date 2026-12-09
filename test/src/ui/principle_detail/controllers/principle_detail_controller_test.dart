import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_principle_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/principle_detail_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/principle_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/save_principle_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/principle_repository.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/ui/principle_detail/controllers/principle_detail_controller.dart';
import 'package:project_tracker/src/ui/principle_detail/controllers/improve_writing_store.dart';
import 'package:project_tracker/src/ui/principle_detail/controllers/principle_detail_store.dart';
import 'package:project_tracker/src/ui/terminal/controllers/terminal_controller.dart';

class _MockPrincipleRepository extends Mock implements PrincipleRepository {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

class _MockTerminalController extends Mock implements TerminalController {}

const _principle = HarnessPrincipleEntity(
  id: '0001-enum-suffix',
  title: 'Enums end with Enum',
  statement: '',
  explanation: 'Names tell the type apart.',
  implementation: 'Code style: enum types end with Enum.',
);

HarnessPrincipleEntity _fromParams(SavePrincipleParamsEntity params) =>
    HarnessPrincipleEntity(
      id: params.id,
      title: params.title,
      statement: params.statement,
      explanation: params.explanation,
      implementation: params.implementation,
      status: params.status,
      groupId: params.groupId,
      importance: params.importance,
    );

PrincipleDetailEntity _detail(HarnessPrincipleEntity principle) =>
    PrincipleDetailEntity(principle: principle, groups: const []);

void main() {
  late StreamController<Result<void>> changes;
  late _MockTrackerWatchRepository watchRepository;
  late _MockPrincipleRepository repository;
  late PrincipleDetailStore store;
  late PrincipleDetailController controller;

  setUpAll(() {
    registerFallbackValue(
      const SavePrincipleParamsEntity(
        id: '',
        title: '',
        statement: '',
        explanation: '',
        implementation: '',
        status: PrincipleStatusEnum.active,
        groupId: null,
        importance: 50,
      ),
    );
  });

  setUp(() {
    changes = StreamController<Result<void>>.broadcast();
    watchRepository = _MockTrackerWatchRepository();
    when(watchRepository.watchChanges).thenAnswer((_) => changes.stream);
    repository = _MockPrincipleRepository();
    when(() => repository.savePrinciple(any())).thenAnswer(
      (invocation) async => Result.success(
        _detail(
          _fromParams(
            invocation.positionalArguments.single as SavePrincipleParamsEntity,
          ),
        ),
      ),
    );
    store = PrincipleDetailStore();
    controller = PrincipleDetailController(
      repository,
      watchRepository,
      id: '0001-enum-suffix',
      store: store,
      improveWritingStore: ImproveWritingStore(),
      terminalController: _MockTerminalController(),
    );
  });

  tearDown(() => changes.close());

  test(
    'given watching twice when starting then the store keeps one subscription',
    () {
      controller.startWatchingChanges();
      final subscription = store.changesSubscription;
      controller.startWatchingChanges();

      expect(store.changesSubscription, same(subscription));
      verify(watchRepository.watchChanges).called(1);
    },
  );

  test(
    'given a filled principle when initialising then it shows, not the form',
    () async {
      when(
        () => repository.getPrinciple('0001-enum-suffix'),
      ).thenAnswer((_) async => Result.success(_detail(_principle)));

      await controller.init();

      expect(store.state, isA<PrincipleDetailStoreSuccessState>());
      expect(store.isEditing, isFalse);
    },
  );

  test(
    'given a blank new principle when initialising then the form opens with its title',
    () async {
      when(() => repository.getPrinciple('0001-enum-suffix')).thenAnswer(
        (_) async => Result.success(
          _detail(
            const HarnessPrincipleEntity(
              id: '0001-enum-suffix',
              title: 'New one',
              statement: '',
              explanation: '',
              implementation: '',
              status: PrincipleStatusEnum.inactive,
            ),
          ),
        ),
      );

      await controller.init();

      expect(store.isEditing, isTrue);
      expect(store.titleController.text, 'New one');
      expect(store.status, PrincipleStatusEnum.inactive);
    },
  );

  test('given no id when refreshing then it fails with not found', () async {
    final controller = PrincipleDetailController(
      repository,
      watchRepository,
      id: null,
      store: store,
      improveWritingStore: ImproveWritingStore(),
      terminalController: _MockTerminalController(),
    );

    await expectLater(controller.refresh(), throwsA(anything));

    expect(
      store.state,
      isA<PrincipleDetailStoreFailureState>().having(
        (state) => state.failure,
        'failure',
        isA<PrincipleNotFoundFailure>(),
      ),
    );
  });

  test(
    'given an active principle when toggling its status then it is saved under analysis',
    () async {
      store.state = PrincipleDetailStoreState.success(_detail(_principle));

      await controller.toggleStatus();

      final params =
          verify(() => repository.savePrinciple(captureAny())).captured.single
              as SavePrincipleParamsEntity;
      expect(params.status, PrincipleStatusEnum.inactive);
      expect(params.explanation, _principle.explanation);
    },
  );

  test(
    'given a principle at 50% when the slider is released at 85 then it is saved as essential',
    () async {
      store.state = PrincipleDetailStoreState.success(_detail(_principle));

      controller.dragImportance(70);
      expect(store.importance, 70);
      verifyNever(() => repository.savePrinciple(any()));

      await controller.saveImportance(85);

      final params =
          verify(() => repository.savePrinciple(captureAny())).captured.single
              as SavePrincipleParamsEntity;
      expect(params.importance, 85);
      expect(store.importance, 85);
    },
  );

  test('given a deleted principle then the store says so', () async {
    when(
      () => repository.deletePrinciple('0001-enum-suffix'),
    ).thenAnswer((_) async => const Result.success());

    await controller.delete();

    expect(store.state, isA<PrincipleDetailStoreDeletedState>());
  });
}
