import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/dto/models/pubspec_model.dart';
import 'package:project_tracker/src/external/dto/models/records/feature_map_project_record.dart';
import 'package:project_tracker/src/external/formats/feature_map_format.dart';

PubspecModel _package(String project, String name) => PubspecModel(
  name: name,
  version: '0.1.0',
  description: '',
  directory: '/p/$project/packages/$name',
  pathDependencies: const [],
);

FeatureMapProjectRecord _input(
  String name, {
  bool hasApp = true,
  List<PubspecModel> packages = const [],
  List<String> dependencies = const [],
}) => FeatureMapProjectRecord(
  project: TrackedProjectEntity(name: name, path: '/p/$name'),
  hasApp: hasApp,
  packages: packages,
  pathDependencies: dependencies,
);

void main() {
  test(
    'given a library and apps depending on its packages when building then each feature lists its users and each app its features',
    () {
      final map = FeatureMapFormat(
        projects: [
          _input(
            'music_lib',
            hasApp: false,
            packages: [
              _package('music_lib', 'sheet_music'),
              _package('music_lib', 'pitch_detection'),
            ],
          ),
          _input(
            'vaibe_piano',
            packages: [_package('vaibe_piano', 'app_l10n')],
            dependencies: [
              '/p/music_lib/packages/sheet_music',
              '/p/vaibe_piano/packages/app_l10n',
            ],
          ),
          _input(
            'violin_app',
            dependencies: ['/p/music_lib/packages/pitch_detection'],
          ),
          _input('smartpad'),
        ],
      ).toEntity();

      expect(map.libraries.map((library) => library.project.name), [
        'music_lib',
      ]);
      expect(
        {for (final feature in map.features) feature.name: feature.usedBy},
        {
          'sheet_music': ['vaibe_piano'],
          'pitch_detection': ['violin_app'],
        },
      );
      expect(
        {
          for (final consumer in map.consumers)
            consumer.project.name: consumer.features,
        },
        {
          'vaibe_piano': ['music_lib/sheet_music'],
          'violin_app': ['music_lib/pitch_detection'],
          'smartpad': <String>[],
        },
      );
    },
  );

  test(
    'given an app whose packages another app depends on when building then it counts as a library',
    () {
      final map = FeatureMapFormat(
        projects: [
          _input(
            'app_template',
            packages: [_package('app_template', 'custom_go_router')],
          ),
          _input(
            'gamerpg',
            dependencies: ['/p/app_template/packages/custom_go_router'],
          ),
        ],
      ).toEntity();

      expect(map.libraries.single.project.name, 'app_template');
      expect(map.consumers.single.features, ['app_template/custom_go_router']);
    },
  );

  test(
    'given an app that ships feature packages when building then it is a library even before anyone uses it, without its own app packages',
    () {
      final map = FeatureMapFormat(
        projects: [
          _input(
            'feature_lib',
            packages: [
              _package('feature_lib', 'app_l10n'),
              _package('feature_lib', 'feature_auth'),
              _package('feature_lib', 'firebase_auth_adapter'),
            ],
          ),
        ],
      ).toEntity();

      expect(map.consumers, isEmpty);
      expect(map.features.map((feature) => feature.name), [
        'feature_auth',
        'firebase_auth_adapter',
      ]);
    },
  );
}
