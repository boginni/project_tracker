import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/git_remote_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/domain/repositories/git_remote_repository.dart';
import 'package:project_tracker/src/ui/git_remotes/controllers/git_remotes_controller.dart';
import 'package:project_tracker/src/ui/git_remotes/controllers/git_remotes_store.dart';

class _MockRepository extends Mock implements GitRemoteRepository {}

const _origin = GitRemoteEntity(name: 'origin', url: 'git@host:a.git');

void main() {
  late _MockRepository repository;
  late GitRemotesStore store;
  late GitRemotesController controller;

  setUpAll(() {
    registerFallbackValue(_origin);
  });

  setUp(() {
    repository = _MockRepository();
    store = GitRemotesStore();
    controller = GitRemotesController(repository, store: store);
    when(
      () => repository.getRemotes('/p/app'),
    ).thenAnswer((_) async => const Result.success([_origin]));
  });

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Form(key: store.formKey, child: const SizedBox()),
      ),
    );
  }

  testWidgets(
    'given a project when opening then its remotes load and the form is empty',
    (tester) async {
      store.nameController.text = 'leftover';

      await controller.open(name: 'app', path: '/p/app');

      expect(store.projectName, 'app');
      expect(
        (store.state as GitRemotesStoreSuccessState).remotes.single.name,
        'origin',
      );
      expect(store.nameController.text, isEmpty);
    },
  );

  testWidgets(
    'given a remote being edited when submitting then it is updated under its old name',
    (tester) async {
      await pumpForm(tester);
      await controller.open(name: 'app', path: '/p/app');
      when(
        () => repository.updateRemote('/p/app', 'origin', any()),
      ).thenAnswer((_) async => const Result.success(null));

      controller.startEditing(_origin);
      store.urlController.text = ' git@host:b.git ';
      await controller.submit();

      final updated =
          verify(
                () => repository.updateRemote('/p/app', 'origin', captureAny()),
              ).captured.single
              as GitRemoteEntity;

      expect(updated.url, 'git@host:b.git');
      expect(store.editingName, isNull);
    },
  );

  testWidgets(
    'given git refuses a new remote when submitting then its message stays in the form',
    (tester) async {
      await pumpForm(tester);
      await controller.open(name: 'app', path: '/p/app');
      when(() => repository.addRemote('/p/app', any())).thenAnswer(
        (_) async => const Result.failure(
          GitCommandFailure(
            'error: remote origin already exists.',
            StackTrace.empty,
          ),
        ),
      );

      store.nameController.text = 'origin';
      store.urlController.text = 'git@host:a.git';
      await controller.submit();

      expect(
        (store.failure! as GitCommandFailure).output,
        contains('already exists'),
      );
      expect(store.nameController.text, 'origin');
      expect(store.isSubmitting, isFalse);
    },
  );

  testWidgets(
    'given the remote being edited when removing it then the form is cleared',
    (tester) async {
      await controller.open(name: 'app', path: '/p/app');
      when(
        () => repository.removeRemote('/p/app', 'origin'),
      ).thenAnswer((_) async => const Result.success(null));

      controller.startEditing(_origin);
      await controller.remove(_origin);

      expect(store.editingName, isNull);
      verify(() => repository.removeRemote('/p/app', 'origin')).called(1);
    },
  );
}
