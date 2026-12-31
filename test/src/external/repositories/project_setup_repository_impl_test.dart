import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/entities/setup_step_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/flutter_datasource.dart';
import 'package:project_tracker/src/external/datasources/setup_defaults_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_setup_repository_impl.dart';

void main() {
  late Directory sandbox;
  late String project;
  late TrackerDatasource tracker;
  late ProjectSetupRepositoryImpl repository;

  Future<void> write(String path, [String text = '']) async {
    final file = File(p.join(project, path));

    await file.parent.create(recursive: true);
    await file.writeAsString(text);
  }

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('project_setup_test');
    project = p.join(sandbox.path, 'app');
    await Directory(project).create();
    tracker = TrackerDatasource(p.join(sandbox.path, 'tracker'));
    await tracker.saveProjects([
      TrackedProjectEntity(name: 'app', path: project),
    ]);
    repository = ProjectSetupRepositoryImpl(
      tracker,
      const SetupDefaultsDatasource(FlutterDatasource()),
    );
  });

  tearDown(() async {
    await sandbox.delete(recursive: true);
  });

  Future<List<String>> shownSteps() async {
    final result = await repository.getSteps('app');

    return [
      for (final step in result.success)
        '${step.workingDirectory}: ${step.command}',
    ];
  }

  test(
    'given a Flutter workspace when never edited then its default steps cover the packages in order',
    () async {
      await write('pubspec.yaml', '''
name: app
dependencies:
  flutter:
    sdk: flutter
dev_dependencies:
  build_runner: ^2.4.0
''');
      await write('packages/app_l10n/pubspec.yaml', '''
name: app_l10n
resolution: workspace
''');
      await write('packages/app_l10n/l10n.yaml');
      await write('packages/alone/pubspec.yaml', '''
name: alone
dev_dependencies:
  build_runner: any
''');

      const build = 'dart run build_runner build --delete-conflicting-outputs';
      expect(await shownSteps(), [
        ': flutter pub get',
        'packages/alone: flutter pub get',
        'packages/app_l10n: flutter gen-l10n',
        ': $build',
        'packages/alone: $build',
      ]);
    },
  );

  test(
    'given a Dart package and another kind of project when never edited then only the Dart one has steps',
    () async {
      expect(await shownSteps(), isEmpty);
      expect((await repository.getSetupCommand('app')).success, isNull);

      await write('pubspec.yaml', 'name: app');
      expect(await shownSteps(), [': dart pub get']);
    },
  );

  test(
    'given edited steps when saved then they are kept, and the default ones are not written',
    () async {
      await write('pubspec.yaml', 'name: app');
      await repository.setSteps('app', const [
        SetupStepEntity(command: 'make', workingDirectory: 'native'),
      ]);
      expect(await shownSteps(), ['native: make']);

      await repository.setSteps('app', const []);
      expect(await shownSteps(), isEmpty);

      await repository.setSteps('app', const [
        SetupStepEntity(command: 'dart pub get'),
      ]);
      expect((await tracker.getProjects()).single.setupSteps, isNull);
    },
  );

  test(
    'given steps in folders when their command runs then each runs in its own and a failure stops the rest',
    () async {
      await write("it's/here");
      await repository.setSteps('app', const [
        SetupStepEntity(command: 'ls', workingDirectory: "it's"),
        SetupStepEntity(command: 'basename "\$PWD"'),
        SetupStepEntity(command: 'false'),
        SetupStepEntity(command: 'echo never'),
      ]);

      final params = (await repository.getSetupCommand('app')).success;
      final result = await Process.run('sh', [
        '-c',
        params?.initialCommand ?? '',
      ], workingDirectory: params?.workingDirectory);

      expect('${result.stdout}'.trim().split('\n'), ['here', 'app']);
      expect(result.exitCode, isNot(0));
    },
  );
}
