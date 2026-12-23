import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/run_option_entity.dart';
import 'package:project_tracker/src/external/dto/models/tracked_project_model.dart';

void main() {
  test(
    'given a project with run options in projects.json '
    'when it is read and written back '
    'then its run options are kept as shell options, and the harness version change keeps them too',
    () {
      final project = TrackedProjectModel.fromJson({
        'name': 'app',
        'path': '/p/app',
        'runOptions': [
          {'name': 'Server', 'command': 'dart run bin/server.dart'},
        ],
      });
      final marked = TrackedProjectModel.fromEntity(
        project.withHarnessVersion('abc'),
      );

      expect(marked.toJson()['runOptions'], [
        {
          'name': 'Server',
          'kind': 'shell',
          'command': 'dart run bin/server.dart',
        },
      ]);
      expect(
        TrackedProjectModel.fromEntity(
          project.withRunOptions(const <RunOptionEntity>[]),
        ).toJson()['runOptions'],
        isEmpty,
      );
      expect(
        TrackedProjectModel.fromJson(const {
          'name': 'app',
          'path': '/p/app',
        }).runOptions,
        isNull,
      );
    },
  );
}
