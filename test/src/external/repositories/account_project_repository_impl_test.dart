import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_group_entity.dart';
import 'package:project_tracker/src/external/dto/models/account_group_model.dart';
import 'package:project_tracker/src/external/dto/models/account_setup_model.dart';
import 'package:project_tracker/src/domain/dto/entities/account_project_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/account_layers_datasource.dart';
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
    registerFallbackValue(
      const HarnessSetupEntity(id: '', name: '', templateDirectory: ''),
    );
    registerFallbackValue(
      const ProjectGroupEntity(id: '', name: '', setupId: '', directory: ''),
    );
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
      AccountLayersDatasource(
        firestore,
        tracker,
        projectsDirectory: '/projects',
      ),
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
      const music = ProjectGroupEntity(
        id: 'music',
        name: 'music',
        setupId: 'app_template',
        directory: '/tracker/groups/music',
      );
      when(() => tracker.getGroups()).thenAnswer((_) async => [music]);
      when(
        () => tracker.readGroupClaudeMd(music),
      ).thenAnswer((_) async => '# Music');
      when(() => tracker.getSetups()).thenAnswer(
        (_) async => [
          const HarnessSetupEntity(
            id: 'app_template',
            name: 'app_template',
            templateDirectory: '/home/me/StudioProjects/app_template',
          ),
        ],
      );

      final result = await repository.saveLocalProjects();

      final group =
          verify(
                () =>
                    firestore.setDocument('users/u/groups/music', captureAny()),
              ).captured.single
              as Map<String, dynamic>;
      final setup =
          verify(
                () => firestore.setDocument(
                  'users/u/setups/app_template',
                  captureAny(),
                ),
              ).captured.single
              as Map<String, dynamic>;

      expect(group['claudeMd'], {'stringValue': '# Music'});
      expect(setup['template'], {'stringValue': 'app_template'});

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
        () => firestore.listDocuments('users/u/setups'),
      ).thenAnswer((_) async => []);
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

  test(
    'given a project whose group and setup exist only in the account when '
    'cloning then both are recreated and the clone keeps its group',
    () async {
      when(() => tracker.getSetups()).thenAnswer((_) async => []);
      when(() => tracker.getGroups()).thenAnswer((_) async => []);
      when(() => tracker.getProjects()).thenAnswer((_) async => []);
      when(() => tracker.saveProjects(any())).thenAnswer((_) async {});
      when(() => tracker.saveSetup(any())).thenAnswer((_) async {});
      when(
        () => tracker.saveGroup(any(), claudeMd: any(named: 'claudeMd')),
      ).thenAnswer((_) async {});
      when(
        () => tracker.groupDirectory('music'),
      ).thenReturn('/tracker/groups/music');
      when(() => firestore.listDocuments('users/u/groups')).thenAnswer(
        (_) async => [
          {
            'fields': const AccountGroupModel(
              id: 'music',
              name: 'music',
              setupId: 'app_template',
              claudeMd: '# Music',
            ).toFirestore(),
          },
        ],
      );
      when(() => firestore.listDocuments('users/u/setups')).thenAnswer(
        (_) async => [
          {
            'fields': const AccountSetupModel(
              id: 'app_template',
              name: 'app_template',
              templateName: 'app_template',
            ).toFirestore(),
          },
        ],
      );
      when(
        () => remote.clone('url-a', '/projects/music_lib'),
      ).thenAnswer((_) async {});

      await repository.cloneProjects(const [
        AccountProjectEntity(
          name: 'music_lib',
          remoteUrl: 'url-a',
          isSaved: true,
          groupId: 'music',
        ),
      ]);

      final setup =
          verify(() => tracker.saveSetup(captureAny())).captured.single
              as HarnessSetupEntity;
      expect(setup.templateDirectory, '/projects/app_template');
      verify(
        () => tracker.saveGroup(any(), claudeMd: '# Music'),
      ).called(1);

      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;
      expect(saved.single.groupId, 'music');
    },
  );

  test(
    'given tracked projects, one not on this computer, when cloning the '
    'missing ones then it is cloned into its own path and one with no saved '
    'remote fails',
    () async {
      when(() => firestore.listDocuments('users/u/projects')).thenAnswer(
        (_) async => [
          _document(
            const AccountProjectModel(name: 'music_lib', remoteUrl: 'url-a'),
          ),
          _document(const AccountProjectModel(name: 'smartpad')),
        ],
      );
      when(() => tracker.getProjects()).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(name: 'music_lib', path: '/mac/music_lib'),
          TrackedProjectEntity(name: 'smartpad', path: '/mac/smartpad'),
          TrackedProjectEntity(name: 'here', path: '/mac/here'),
        ],
      );
      when(() => remote.isCloned('/mac/here')).thenAnswer((_) async => true);
      when(
        () => remote.isCloned(any(that: isNot('/mac/here'))),
      ).thenAnswer((_) async => false);
      when(
        () => remote.clone('url-a', '/mac/music_lib'),
      ).thenAnswer((_) async {});

      final events = await repository.cloneTrackedProjects([
        'music_lib',
        'smartpad',
        'here',
      ]).toList();
      final results = events.last.success.results;

      expect(
        [for (final event in events) event.success.currentProjectName],
        ['music_lib', 'smartpad', null],
      );
      expect(
        [for (final event in events) event.success.results.length],
        [0, 1, 2],
      );
      expect(events.first.success.total, 2);

      expect(
        {
          for (final result in results)
            result.repository.name: result.isSuccess,
        },
        {'music_lib': true, 'smartpad': false},
      );
      verify(() => remote.clone('url-a', '/mac/music_lib')).called(1);
    },
  );

  test(
    'given a tracked project whose folder is missing when listing the account '
    'then it can be cloned',
    () async {
      when(() => firestore.listDocuments('users/u/projects')).thenAnswer(
        (_) async => [
          _document(
            const AccountProjectModel(name: 'music_lib', remoteUrl: 'url-a'),
          ),
        ],
      );
      when(() => locals.getProjects()).thenAnswer(
        (_) async => const [
          LocalProjectRemoteRecord(
            project: TrackedProjectEntity(
              name: 'music_lib',
              path: '/mac/music_lib',
            ),
            isCloned: false,
          ),
        ],
      );

      final projects = (await repository.getProjects()).success;

      expect(projects.single.canBeCloned, isTrue);
      expect(projects.single.canBeAdded, isFalse);
    },
  );

  test(
    'given account projects, one already tracked, when adding them then only the new one is tracked and nothing is cloned',
    () async {
      const tracked = TrackedProjectEntity(name: 'here', path: '/mac/here');
      when(() => tracker.getSetups()).thenAnswer((_) async => []);
      when(() => tracker.getGroups()).thenAnswer(
        (_) async => const [
          ProjectGroupEntity(
            id: 'music',
            name: 'music',
            setupId: '',
            directory: '/tracker/groups/music',
          ),
        ],
      );
      when(() => tracker.getProjects()).thenAnswer((_) async => [tracked]);
      when(() => tracker.saveProjects(any())).thenAnswer((_) async {});

      final result = await repository.addProjects(const [
        AccountProjectEntity(
          name: 'music_lib',
          remoteUrl: 'url-a',
          groupId: 'music',
        ),
        AccountProjectEntity(name: 'here', remoteUrl: 'url-b'),
      ]);

      expect(result.isSuccess, isTrue);

      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;

      expect(
        [for (final project in saved) project.name],
        [
          'here',
          'music_lib',
        ],
      );
      expect(saved.first, same(tracked));
      expect(saved.last.path, '/projects/music_lib');
      expect(saved.last.groupId, 'music');
      verifyNever(() => remote.clone(any(), any()));
    },
  );
}
