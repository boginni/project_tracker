import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/account_project_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/account_project_repository.dart';
import 'package:project_tracker/src/ui/account_projects/controllers/account_projects_controller.dart';
import 'package:project_tracker/src/ui/account_projects/controllers/account_projects_store.dart';

class _MockRepository extends Mock implements AccountProjectRepository {}

const _elsewhere = AccountProjectEntity(
  name: 'music_lib',
  remoteUrl: 'url-a',
  isSaved: true,
);
const _withoutRemote = AccountProjectEntity(name: 'smartpad', isSaved: true);
const _here = AccountProjectEntity(
  name: 'gamerpg',
  remoteUrl: 'url-c',
  localPath: '/here/gamerpg',
);

void main() {
  late _MockRepository repository;
  late AccountProjectsStore store;
  late AccountProjectsController controller;

  setUpAll(() {
    registerFallbackValue(<AccountProjectEntity>[]);
  });

  setUp(() {
    repository = _MockRepository();
    store = AccountProjectsStore();
    controller = AccountProjectsController(repository, store: store);
    when(() => repository.getProjects()).thenAnswer(
      (_) async => const Result.success([_elsewhere, _withoutRemote, _here]),
    );
  });

  test(
    'given a signed-out user when opening then it shows the sign-in screen without reporting an error',
    () async {
      when(
        () => repository.getProjects(),
      ).thenAnswer((_) async => const Result.failure(SignedOutFailure()));

      await controller.init();

      expect(
        (store.state as AccountProjectsStoreFailureState).failure,
        isA<SignedOutFailure>(),
      );
    },
  );

  test(
    'given the projects when selecting all then only those that can be cloned are picked',
    () async {
      await controller.init();

      controller.toggleAll();
      expect(store.selectedNames, {'music_lib'});

      controller.toggle(_withoutRemote);
      controller.toggle(_here);
      expect(store.selectedNames, {'music_lib'});

      controller.toggleAll();
      expect(store.selectedNames, isEmpty);
    },
  );

  test(
    'given a clone that fails when cloning then the failed one stays picked',
    () async {
      when(() => repository.cloneProjects(any())).thenAnswer(
        (_) async => const Result.success([
          GitActionResultEntity(
            repository: GitRepositoryEntity(
              name: 'music_lib',
              path: '/projects/music_lib',
            ),
            isSuccess: false,
            output: 'repository not found',
          ),
        ]),
      );
      await controller.init();
      controller.toggle(_elsewhere);

      await controller.cloneSelected();

      expect(store.isCloning, isFalse);
      expect(store.selectedNames, {'music_lib'});
      expect(store.cloneResults['music_lib']!.isSuccess, isFalse);
      verify(() => repository.cloneProjects([_elsewhere])).called(1);
    },
  );

  test(
    'given one picked project already added when adding then only the other is added and nothing is cloned',
    () async {
      const added = AccountProjectEntity(
        name: 'violin_app',
        remoteUrl: 'url-d',
        isSaved: true,
        isTracked: true,
      );
      when(
        () => repository.getProjects(),
      ).thenAnswer((_) async => const Result.success([_elsewhere, added]));
      when(
        () => repository.addProjects(any()),
      ).thenAnswer((_) async => const Result.success(null));
      await controller.init();
      controller.toggleAll();

      await controller.addSelected();

      verify(() => repository.addProjects([_elsewhere])).called(1);
      verifyNever(() => repository.cloneProjects(any()));
      expect(store.isAdding, isFalse);
      expect(store.selectedNames, isEmpty);
    },
  );
}
