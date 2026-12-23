import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/account_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/firestore_datasource.dart';
import 'package:project_tracker/src/external/datasources/git_remote_datasource.dart';
import 'package:project_tracker/src/external/datasources/local_project_remotes_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/dto/models/account_project_model.dart';
import 'package:project_tracker/src/external/dto/models/records/local_project_remote_record.dart';
import 'package:project_tracker/src/external/repositories/account_project_repository_impl.dart';

class _MockFirestore extends Mock implements FirestoreDatasource {}

class _MockLocals extends Mock implements LocalProjectRemotesDatasource {}

class _MockRemote extends Mock implements GitRemoteDatasource {}

class _MockTracker extends Mock implements TrackerDatasource {}

Map<String, dynamic> _document(AccountProjectModel model) => {
  'name':
      'projects/p/databases/(default)/documents/users/u/projects/${model.name}',
  'fields': model.toFirestore(),
};

void main() {
  late _MockFirestore firestore;
  late _MockLocals locals;
  late _MockRemote remote;
  late _MockTracker tracker;
  late AccountProjectRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(<TrackedProjectEntity>[]);
  });

  setUp(() {
    firestore = _MockFirestore();
    locals = _MockLocals();
    remote = _MockRemote();
    tracker = _MockTracker();
    repository = AccountProjectRepositoryImpl(
      firestore,
      locals,
      remote,
      tracker,
      projectsDirectory: '/projects',
    );
    when(() => firestore.currentUserId()).thenAnswer((_) async => 'u');
  });

  test(
    'given saved and local projects when loading then they are joined by name',
    () async {
      when(() => firestore.listDocuments('users/u/projects')).thenAnswer(
        (_) async => [
          _document(
            const AccountProjectModel(name: 'music_lib', remoteUrl: 'url-a'),
          ),
          _document(const AccountProjectModel(name: 'smartpad')),
        ],
      );
      when(() => locals.getProjects()).thenAnswer(
        (_) async => [
          const LocalProjectRemoteRecord(
            project: TrackedProjectEntity(
              name: 'music_lib',
              path: '/here/music_lib',
            ),
            remoteUrl: 'url-a',
          ),
          const LocalProjectRemoteRecord(
            project: TrackedProjectEntity(
              name: 'gamerpg',
              path: '/here/gamerpg',
            ),
            remoteUrl: null,
          ),
        ],
      );

      final projects = (await repository.getProjects()).success;
      final byName = {for (final project in projects) project.name: project};

      expect(byName.keys, ['gamerpg', 'music_lib', 'smartpad']);
      expect(byName['music_lib']!.isSaved, isTrue);
      expect(byName['music_lib']!.isOnThisMachine, isTrue);
      expect(byName['gamerpg']!.isSaved, isFalse);
      expect(byName['smartpad']!.isOnThisMachine, isFalse);
      expect(byName['smartpad']!.canBeCloned, isFalse);
    },
  );

  test(
    'given no signed-in user when loading then it fails with signed out',
    () async {
      when(
        () => firestore.currentUserId(),
      ).thenThrow(const SignedOutFailure());

      final result = await repository.getProjects();

      expect(result.failure, isA<SignedOutFailure>());
    },
  );

  test(
    'given local projects when saving then each is written with its remote',
    () async {
      when(() => locals.getProjects()).thenAnswer(
        (_) async => [
          const LocalProjectRemoteRecord(
            project: TrackedProjectEntity(
              name: 'music_lib',
              path: '/here/music_lib',
              setupId: 'app_template',
            ),
            remoteUrl: 'url-a',
          ),
        ],
      );
      when(
        () => firestore.setDocument(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.saveLocalProjects();

      expect(result.isSuccess, isTrue);

      final fields =
          verify(
                () => firestore.setDocument(
                  'users/u/projects/music_lib',
                  captureAny(),
                ),
              ).captured.single
              as Map<String, dynamic>;

      expect(fields['remoteUrl'], {'stringValue': 'url-a'});
      expect(fields['setup'], {'stringValue': 'app_template'});
    },
  );

  test(
    'given projects to clone when cloning then the cloned are tracked and the failures reported',
    () async {
      when(() => tracker.getSetups()).thenAnswer((_) async => []);
      when(() => tracker.getGroups()).thenAnswer((_) async => []);
      when(() => tracker.getProjects()).thenAnswer((_) async => []);
      when(() => tracker.saveProjects(any())).thenAnswer((_) async {});
      when(
        () => remote.clone('url-a', '/projects/music_lib'),
      ).thenAnswer((_) async {});
      when(
        () => remote.clone('url-b', '/projects/broken'),
      ).thenThrow(Exception('repository not found'));

      final results = (await repository.cloneProjects(const [
        AccountProjectEntity(
          name: 'music_lib',
          remoteUrl: 'url-a',
          isSaved: true,
          setupId: 'gone',
        ),
        AccountProjectEntity(name: 'broken', remoteUrl: 'url-b', isSaved: true),
        AccountProjectEntity(name: 'smartpad', isSaved: true),
      ])).success;

      expect(
        {
          for (final result in results)
            result.repository.name: result.isSuccess,
        },
        {'music_lib': true, 'broken': false, 'smartpad': false},
      );

      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;

      expect(saved.single.name, 'music_lib');
      expect(saved.single.path, '/projects/music_lib');
      expect(saved.single.setupId, isNull);
      verifyNever(() => remote.clone(any(), '/projects/smartpad'));
    },
  );
}
