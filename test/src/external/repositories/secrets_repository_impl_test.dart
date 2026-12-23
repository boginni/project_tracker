import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/firestore_datasource.dart';
import 'package:project_tracker/src/domain/dto/entities/secret_file_status_enum.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/secret_candidates_datasource.dart';
import 'package:project_tracker/src/external/datasources/secret_files_datasource.dart';
import 'package:project_tracker/src/external/datasources/secrets_check_datasource.dart';
import 'package:project_tracker/src/external/datasources/secrets_cipher_datasource.dart';
import 'package:project_tracker/src/external/datasources/secrets_key_datasource.dart';
import 'package:project_tracker/src/external/repositories/secrets_repository_impl.dart';

class _MockFirestore extends Mock implements FirestoreDatasource {}

class _MockFilePicker extends Mock implements FilePicker {}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}

void main() {
  late Directory root;
  late _MockFirestore firestore;
  late SecretsRepositoryImpl repository;
  late String keyPath;
  final saved = <String, Map<String, dynamic>>{};

  Future<String> writeKey(String name, int seed) async {
    final file = File('${root.path}/$name');
    await file.writeAsString(base64Encode(List.filled(32, seed)));

    return file.path;
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('secrets_test');
    saved.clear();
    firestore = _MockFirestore();
    when(firestore.currentUserId).thenAnswer((_) async => 'me');
    when(() => firestore.setDocument(any(), any())).thenAnswer((
      invocation,
    ) async {
      saved[invocation.positionalArguments[0] as String] =
          invocation.positionalArguments[1] as Map<String, dynamic>;
    });
    when(() => firestore.listDocuments(any())).thenAnswer((invocation) async {
      final collection = invocation.positionalArguments.single as String;

      return [
        for (final entry in saved.entries)
          if (entry.key.startsWith('$collection/')) {'fields': entry.value},
      ];
    });
    repository = SecretsRepositoryImpl(
      firestore,
      const SecretFilesDatasource(),
      SecretsCipherDatasource(AesGcm.with256bits()),
      SecretsKeyDatasource(_MockFilePicker()),
      const SecretsCheckDatasource(
        SecretFilesDatasource(),
        SecretCandidatesDatasource(),
        _InlineIsolateDatasource(),
      ),
    );
    keyPath = await writeKey('good.key', 7);
  });

  tearDown(() => root.delete(recursive: true));

  test(
    'given secrets in a project when pushed and pulled on a fresh copy '
    'then each file comes back in secrets/ and at its original path',
    () async {
      final app = Directory('${root.path}/app');
      final secret = File('${app.path}/secrets/lib/firebase_options.dart');
      await secret.create(recursive: true);
      await secret.writeAsString('const apiKey = "abc";');

      final pushed = await repository.pushSecrets([
        ProjectIdentityEntity(name: 'app', path: app.path),
      ], keyPath: keyPath);

      expect(pushed.success.single.fileCount, 1);
      expect(jsonEncode(saved), isNot(contains('abc')));

      final copy = Directory('${root.path}/copy');
      final pulled = await repository.pullSecrets([
        ProjectIdentityEntity(name: 'app', path: copy.path),
      ], keyPath: keyPath);

      expect(pulled.success.single.fileCount, 1);
      expect(
        await File('${copy.path}/lib/firebase_options.dart').readAsString(),
        'const apiKey = "abc";',
      );
      expect(
        await File(
          '${copy.path}/secrets/lib/firebase_options.dart',
        ).readAsString(),
        'const apiKey = "abc";',
      );
    },
  );

  test('given secrets pushed with one key when pulled with another then the '
      'project reports the wrong key and writes nothing', () async {
    final app = Directory('${root.path}/app');
    final secret = File('${app.path}/secrets/.env');
    await secret.create(recursive: true);
    await secret.writeAsString('TOKEN=1');
    await repository.pushSecrets([
      ProjectIdentityEntity(name: 'app', path: app.path),
    ], keyPath: keyPath);

    final copy = Directory('${root.path}/copy');
    final pulled = await repository.pullSecrets([
      ProjectIdentityEntity(name: 'app', path: copy.path),
    ], keyPath: await writeKey('other.key', 9));

    expect(pulled.success.single.failure, isA<SecretsWrongKeyFailure>());
    expect(await File('${copy.path}/.env').exists(), isFalse);
  });

  test('given a project without a secrets folder when pushed then only that '
      'project fails', () async {
    final pushed = await repository.pushSecrets([
      ProjectIdentityEntity(name: 'empty', path: '${root.path}/empty'),
    ], keyPath: keyPath);

    expect(pushed.success.single.failure, isA<NoSecretsFolderFailure>());
  });

  test(
    'given no key chosen when pushed then it fails before reading',
    () async {
      final pushed = await repository.pushSecrets(const [], keyPath: null);

      expect(pushed.failure, isA<SecretsKeyNotChosenFailure>());
    },
  );

  test('given a saved secret whose path leaves the project when pulled then '
      'nothing is written outside it', () async {
    saved['users/me/projects/app/secrets/x'] = {
      'path': {'stringValue': '../outside.txt'},
    };

    await repository.pullSecrets([
      ProjectIdentityEntity(name: 'app', path: '${root.path}/app'),
    ], keyPath: keyPath);

    expect(await File('${root.path}/outside.txt').exists(), isFalse);
  });

  Future<void> writeFile(String path, String text) async {
    final file = File('${root.path}/app/$path');

    await file.parent.create(recursive: true);
    await file.writeAsString(text);
  }

  ProjectIdentityEntity app() =>
      ProjectIdentityEntity(name: 'app', path: '${root.path}/app');

  test('given saved secrets, one changed and one missing in the project when '
      'reading them then each has its status', () async {
    await writeFile('secrets/.env', 'A=1');
    await writeFile('.env', 'A=1');
    await writeFile('secrets/lib/firebase_options.dart', 'old');
    await writeFile('lib/firebase_options.dart', 'new');
    await writeFile('secrets/key.properties', 'k');

    final secrets = (await repository.getProjectSecrets([app()])).success;

    expect(
      {
        for (final file in secrets.single.files) file.path: file.status,
      },
      {
        '.env': SecretFileStatusEnum.same,
        'key.properties': SecretFileStatusEnum.notInstalled,
        'lib/firebase_options.dart': SecretFileStatusEnum.changed,
      },
    );
    expect(secrets.single.hasChanges, isTrue);
  });

  test('given saved secrets when installed then each is copied where it '
      'belongs', () async {
    await writeFile('secrets/lib/firebase_options.dart', 'saved');

    final transfers = (await repository.installSecrets([app()])).success;

    expect(transfers.single.fileCount, 1);
    expect(
      await File('${root.path}/app/lib/firebase_options.dart').readAsString(),
      'saved',
    );
  });

  test('given a changed project file when saved then secrets has the new '
      'copy', () async {
    await writeFile('secrets/.env', 'old');
    await writeFile('.env', 'new');

    await repository.saveSecrets('${root.path}/app', ['.env']);

    expect(await File('${root.path}/app/secrets/.env').readAsString(), 'new');
  });

  test('given secret-looking files, examples and build output when checking '
      'then only the unsaved real ones are found', () async {
    await writeFile('secrets/.env', 'A=1');
    await writeFile('.env', 'A=1');
    await writeFile('example.env', 'A=');
    await writeFile('server/.env.production', 'B=2');
    await writeFile('android/app/google-services.json', '{}');
    await writeFile('android/upload.jks', 'x');
    await writeFile('build/app/google-services.json', '{}');
    await writeFile('lib/main.dart', 'void main() {}');

    final unsaved = (await repository.findUnsavedSecrets(
      '${root.path}/app',
    )).success;

    expect(unsaved, [
      'android/app/google-services.json',
      'android/upload.jks',
      'server/.env.production',
    ]);
  });
}
