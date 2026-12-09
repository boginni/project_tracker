import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/feature_consumer_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/feature_library_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/feature_map_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/library_feature_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/repositories/feature_repository.dart';
import 'package:project_tracker/src/ui/features/controllers/feature_graph_node_kind_enum.dart';
import 'package:project_tracker/src/ui/features/controllers/features_controller.dart';
import 'package:project_tracker/src/ui/features/controllers/features_store.dart';

class _MockFeatureRepository extends Mock implements FeatureRepository {}

LibraryFeatureEntity _feature(String name, List<String> usedBy) =>
    LibraryFeatureEntity(
      library: 'music_lib',
      name: name,
      version: '0.1.0',
      description: '',
      directory: '/p/music_lib/packages/$name',
      usedBy: usedBy,
    );

FeatureConsumerEntity _consumer(String name, List<String> features) =>
    FeatureConsumerEntity(
      project: TrackedProjectEntity(name: name, path: '/p/$name'),
      features: features,
    );

final _map = FeatureMapEntity(
  libraries: [
    FeatureLibraryEntity(
      project: const TrackedProjectEntity(name: 'music_lib', path: '/p/m'),
      features: [
        _feature('sheet_music', ['vaibe_piano']),
        _feature('pitch_detection', ['vaibe_piano', 'violin_app']),
      ],
    ),
  ],
  consumers: [
    _consumer('vaibe_piano', [
      'music_lib/pitch_detection',
      'music_lib/sheet_music',
    ]),
    _consumer('violin_app', ['music_lib/pitch_detection']),
  ],
);

void main() {
  late _MockFeatureRepository repository;
  late FeaturesStore store;
  late FeaturesController controller;

  setUp(() {
    repository = _MockFeatureRepository();
    store = FeaturesStore();
    controller = FeaturesController(repository, store: store);
  });

  test(
    'given no libraries when loading then the page shows the empty state',
    () async {
      when(repository.getFeatureMap).thenAnswer(
        (_) async => const Result.success(
          FeatureMapEntity(libraries: [], consumers: []),
        ),
      );

      await controller.init();

      expect(store.state, isA<FeaturesStoreEmptyState>());
    },
  );

  test(
    'given a project selected when highlighting then its features, their library and only that project light up',
    () {
      controller.select(FeatureGraphNodeKindEnum.project, 'violin_app');

      final highlight = store.selection!.highlightIn(_map);

      expect(highlight.features, {'music_lib/pitch_detection'});
      expect(highlight.libraries, {'music_lib'});
      expect(highlight.projects, {'violin_app'});
    },
  );

  test(
    'given a feature selected when highlighting then every project using it lights up',
    () {
      controller.select(
        FeatureGraphNodeKindEnum.feature,
        'music_lib/pitch_detection',
      );

      expect(store.selection!.highlightIn(_map).projects, {
        'vaibe_piano',
        'violin_app',
      });
    },
  );

  test('given a node selected when selecting it again then it clears', () {
    controller
      ..select(FeatureGraphNodeKindEnum.library, 'music_lib')
      ..select(FeatureGraphNodeKindEnum.library, 'music_lib');

    expect(store.selection, isNull);
  });
}
