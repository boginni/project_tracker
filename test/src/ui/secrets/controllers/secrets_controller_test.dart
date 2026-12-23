import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_secrets_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/secret_file_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/secret_file_status_enum.dart';
import 'package:project_tracker/src/domain/dto/entities/secrets_transfer_entity.dart';
import 'package:project_tracker/src/domain/repositories/secrets_repository.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_action_enum.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_controller.dart';
import 'package:project_tracker/src/ui/secrets/controllers/secrets_store.dart';

class _MockSecretsRepository extends Mock implements SecretsRepository {}

void main() {
  const clean = ProjectIdentityEntity(name: 'clean', path: '/p/clean');
  const edited = ProjectIdentityEntity(name: 'edited', path: '/p/edited');

  late _MockSecretsRepository repository;
  late SecretsController controller;

  setUpAll(() => registerFallbackValue(<ProjectIdentityEntity>[]));

  setUp(() {
    repository = _MockSecretsRepository();
    controller = SecretsController(
      repository,
      Settings(
        InMemorySettingsDatasource(),
        plugins: const [ProjectTrackerSettings()],
      ),
      store: SecretsStore(),
    );
    when(() => repository.getProjectSecrets(any())).thenAnswer(
      (_) async => const Result.success([
        ProjectSecretsEntity(
          project: clean,
          files: [
            SecretFileEntity(path: '.env', status: SecretFileStatusEnum.same),
          ],
        ),
        ProjectSecretsEntity(
          project: edited,
          files: [
            SecretFileEntity(
              path: '.env',
              status: SecretFileStatusEnum.changed,
            ),
          ],
        ),
      ]),
    );
  });

  test('given many projects, one with changed files, when installing them all '
      'then the changed one is left out', () async {
    when(() => repository.installSecrets(any())).thenAnswer(
      (_) async => const Result.success([
        SecretsTransferEntity(projectName: 'clean', fileCount: 1),
      ]),
    );

    await controller.open([clean, edited], isBulk: true);
    await controller.run(SecretsActionEnum.install);

    final installed =
        verify(() => repository.installSecrets(captureAny())).captured.single
            as List<ProjectIdentityEntity>;
    expect(installed.map((project) => project.name), ['clean']);
    expect(controller.store.transfers.single.fileCount, 1);
  });

  test('given changed files when saving then only the changed project and '
      'paths are saved', () async {
    when(
      () => repository.saveSecrets(any(), any()),
    ).thenAnswer((_) async => const Result.success(null));

    await controller.open([clean, edited], isBulk: false);
    await controller.run(SecretsActionEnum.save);

    verify(() => repository.saveSecrets('/p/edited', ['.env'])).called(1);
    verifyNever(() => repository.saveSecrets('/p/clean', any()));
  });

  test('given a check that found files when adding one then it is saved and '
      'no longer listed', () async {
    when(
      () => repository.findUnsavedSecrets('/p/clean'),
    ).thenAnswer((_) async => const Result.success(['a.jks', 'b.pem']));
    when(
      () => repository.saveSecrets(any(), any()),
    ).thenAnswer((_) async => const Result.success(null));

    await controller.open([clean], isBulk: false);
    await controller.check();
    await controller.addUnsaved(clean, ['a.jks']);

    verify(() => repository.saveSecrets('/p/clean', ['a.jks'])).called(1);
    expect(controller.store.unsavedByProject, {
      '/p/clean': ['b.pem'],
    });
  });
}
