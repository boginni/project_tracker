import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/firestore_datasource.dart';
import 'package:project_tracker/src/external/datasources/secret_files_datasource.dart';
import 'package:project_tracker/src/external/datasources/secrets_cipher_datasource.dart';
import 'package:project_tracker/src/external/datasources/secrets_key_datasource.dart';
import 'package:project_tracker/src/external/repositories/secrets_repository_impl.dart';

class _MockFirestore extends Mock implements FirestoreDatasource {}

class _MockFilePicker extends Mock implements FilePicker {}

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
}
