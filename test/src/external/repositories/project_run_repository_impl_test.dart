import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/run_option_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/run_option_kind_enum.dart';
import 'package:project_tracker/src/domain/dto/entities/run_settings_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/flutter_datasource.dart';
import 'package:project_tracker/src/external/datasources/project_file_picker_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/datasources/run_option_files_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_run_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

class _MockFlutterDatasource extends Mock implements FlutterDatasource {}

class _MockFilePicker extends Mock implements ProjectFilePickerDatasource {}

void main() {
  test(
    'given a default device, an override and a non-Flutter project when building run targets then each uses its device',
    () async {
      final tracker = _MockTrackerDatasource();
      final flutter = _MockFlutterDatasource();
      when(tracker.getSettings).thenAnswer(
        (_) async => const RunSettingsEntity(defaultDevice: 'linux'),
      );
      when(tracker.getProjects).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(name: 'app', path: '/p/app'),
          TrackedProjectEntity(
            name: 'violin',
            path: '/p/violin',
            runDevice: 'R58M',
          ),
          TrackedProjectEntity(name: 'server', path: '/p/server'),
        ],
      );
      when(
        () => flutter.isFlutterProject('/p/server'),
      ).thenAnswer((_) async => false);
      when(
        () => flutter.isFlutterProject('/p/app'),
      ).thenAnswer((_) async => true);
      when(
        () => flutter.isFlutterProject('/p/violin'),
      ).thenAnswer((_) async => true);
      when(() => flutter.hasEnvFile('/p/app')).thenAnswer((_) async => true);
      when(
        () => flutter.hasEnvFile('/p/violin'),
      ).thenAnswer((_) async => false);

      final targets = (await ProjectRunRepositoryImpl(
        tracker,
        flutter,
        const RunOptionFilesDatasource(),
        _MockFilePicker(),
      ).runTargets(['app', 'violin', 'server'])).success;

      expect(targets.map((t) => (t.projectName, t.command)), [
        ('app', "flutter run -d 'linux' --dart-define-from-file=.env"),
        ('violin', "flutter run -d 'R58M'"),
      ]);
    },
  );

  group('given projects that never saved run options', () {
    late Directory folder;
    late _MockTrackerDatasource tracker;
    late _MockFlutterDatasource flutter;
    late _MockFilePicker picker;
    late ProjectRunRepositoryImpl repository;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('run_options');
      await Directory('${folder.path}/lib').create();
      await Directory('${folder.path}/bin').create();
      await File('${folder.path}/lib/app.dart').writeAsString('void main() {}');
      await File(
        '${folder.path}/lib/main.dart',
      ).writeAsString('void main() {}');
      await File(
        '${folder.path}/bin/server.dart',
      ).writeAsString('void main() {}');
      await File('${folder.path}/.env').writeAsString('A=1');
      tracker = _MockTrackerDatasource();
      flutter = _MockFlutterDatasource();
      picker = _MockFilePicker();
      repository = ProjectRunRepositoryImpl(
        tracker,
        flutter,
        const RunOptionFilesDatasource(),
        picker,
      );
      when(tracker.getProjects).thenAnswer(
        (_) async => [TrackedProjectEntity(name: 'app', path: folder.path)],
      );
    });

    tearDown(() => folder.delete(recursive: true));

    test(
      'when a Flutter app is read '
      'then it gets a Flutter option on lib/main.dart with its .env',
      () async {
        when(
          () => flutter.isFlutterProject(folder.path),
        ).thenAnswer((_) async => true);

        final options = (await repository.getRunOptions('app')).success;

        expect(options.single.kind, RunOptionKindEnum.flutter);
        expect(options.single.entryPoint, 'lib/main.dart');
        expect(options.single.envFile, '.env');
      },
    );

    test(
      'when a Dart-only project is read '
      'then it gets a Dart option on its bin entry point',
      () async {
        when(
          () => flutter.isFlutterProject(folder.path),
        ).thenAnswer((_) async => false);
        when(
          () => flutter.isDartProject(folder.path),
        ).thenAnswer((_) async => true);

        final options = (await repository.getRunOptions('app')).success;

        expect(options.single.kind, RunOptionKindEnum.dart);
        expect(options.single.entryPoint, 'bin/server.dart');
      },
    );

    test(
      'when the user saved an empty list '
      'then no option is predefined again',
      () async {
        when(tracker.getProjects).thenAnswer(
          (_) async => [
            TrackedProjectEntity(
              name: 'app',
              path: folder.path,
              runOptions: const <RunOptionEntity>[],
            ),
          ],
        );

        expect((await repository.getRunOptions('app')).success, isEmpty);
      },
    );

    test(
      'when a file inside the project is picked '
      'then its path is relative to the project',
      () async {
        when(
          () => picker.pickFile(folder.path),
        ).thenAnswer((_) async => '${folder.path}/lib/app.dart');

        expect(
          (await repository.pickProjectFile('app')).success,
          'lib/app.dart',
        );
      },
    );
  });

  test(
    'given a Dart option on a server package inside the project, with no working directory '
    'when its run target is built '
    'then it runs from that package, with its env file as environment variables',
    () async {
      final folder = await Directory.systemTemp.createTemp('salao');
      addTearDown(() => folder.delete(recursive: true));
      final server = '${folder.path}/server/api';
      await Directory('$server/bin').create(recursive: true);
      await File('$server/pubspec.yaml').writeAsString('name: api');
      await File('$server/bin/server.dart').writeAsString('void main() {}');
      await File('$server/.env').writeAsString('FIREBASE_PROJECT_ID=salao\n');
      final tracker = _MockTrackerDatasource();
      when(tracker.getSettings).thenAnswer(
        (_) async => const RunSettingsEntity(defaultDevice: 'linux'),
      );
      when(tracker.getProjects).thenAnswer(
        (_) async => [
          TrackedProjectEntity(name: 'salao', path: folder.path),
        ],
      );

      final target =
          (await ProjectRunRepositoryImpl(
                tracker,
                _MockFlutterDatasource(),
                const RunOptionFilesDatasource(),
                _MockFilePicker(),
              ).runTargetOf(
                'salao',
                const RunOptionEntity(
                  name: 'Server',
                  kind: RunOptionKindEnum.dart,
                  entryPoint: 'server/api/bin/server.dart',
                  envFile: 'server/api/.env',
                ),
              ))
              .success;

      expect(target.path, server);
      expect(
        target.command,
        "env 'FIREBASE_PROJECT_ID=salao' dart run 'bin/server.dart'",
      );
    },
  );

  test(
    'given a working directory with the entry point and env file written from it, '
    'and another env file at the project root '
    'when its run target is built '
    "then the command runs there with that folder's files",
    () async {
      final folder = await Directory.systemTemp.createTemp('salao');
      addTearDown(() => folder.delete(recursive: true));
      final server = '${folder.path}/server/api';
      await Directory('$server/bin').create(recursive: true);
      await File('$server/bin/server.dart').writeAsString('void main() {}');
      await File('$server/.env').writeAsString('FIREBASE_PROJECT_ID=salao\n');
      await File('${folder.path}/.env').writeAsString('BASE_URL=app\n');
      final tracker = _MockTrackerDatasource();
      when(tracker.getSettings).thenAnswer(
        (_) async => const RunSettingsEntity(defaultDevice: 'linux'),
      );
      when(tracker.getProjects).thenAnswer(
        (_) async => [
          TrackedProjectEntity(name: 'salao', path: folder.path),
        ],
      );

      final target =
          (await ProjectRunRepositoryImpl(
                tracker,
                _MockFlutterDatasource(),
                const RunOptionFilesDatasource(),
                _MockFilePicker(),
              ).runTargetOf(
                'salao',
                const RunOptionEntity(
                  name: 'Server',
                  kind: RunOptionKindEnum.dart,
                  workingDirectory: 'server/api',
                  entryPoint: './bin/server.dart',
                  envFile: '.env',
                ),
              ))
              .success;

      expect(target.path, server);
      expect(
        target.command,
        "env 'FIREBASE_PROJECT_ID=salao' dart run 'bin/server.dart'",
      );
    },
  );

  test(
    'given a project with its own device and one without when reading their run device then each gets its own or the default',
    () async {
      final tracker = _MockTrackerDatasource();
      when(tracker.getSettings).thenAnswer(
        (_) async => const RunSettingsEntity(defaultDevice: 'macos'),
      );
      when(tracker.getProjects).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(name: 'app', path: '/p/app'),
          TrackedProjectEntity(
            name: 'violin',
            path: '/p/violin',
            runDevice: 'R58M',
          ),
        ],
      );
      final repository = ProjectRunRepositoryImpl(
        tracker,
        _MockFlutterDatasource(),
        const RunOptionFilesDatasource(),
        _MockFilePicker(),
      );

      expect((await repository.getRunDeviceOf('app')).success, 'macos');
      expect((await repository.getRunDeviceOf('violin')).success, 'R58M');
    },
  );
}
