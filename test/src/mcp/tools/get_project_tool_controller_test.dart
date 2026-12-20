import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/feature_library_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/feature_map_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_tree_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/library_feature_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/repositories/feature_repository.dart';
import 'package:project_tracker/src/domain/repositories/harness_layer_repository.dart';
import 'package:project_tracker/src/mcp/project_json_format.dart';
import 'package:project_tracker/src/mcp/tools/get_project_tool_controller.dart';

class _MockHarnessLayerRepository extends Mock
    implements HarnessLayerRepository {}

class _MockFeatureRepository extends Mock implements FeatureRepository {}

void main() {
  const app = TrackedProjectEntity(name: 'app', path: '/code/app');
  const library = TrackedProjectEntity(name: 'lib', path: '/code/lib');
  const feature = LibraryFeatureEntity(
    library: 'lib',
    name: 'feature_git',
    version: '0.1.0',
    description: 'Git.',
    directory: '/code/lib/packages/feature_git',
    usedBy: ['app'],
  );
  final layerRepository = _MockHarnessLayerRepository();
  final featureRepository = _MockFeatureRepository();
  final controller = GetProjectToolController(
    layerRepository,
    featureRepository,
    jsonFormat: const ProjectJsonFormat(),
  );

  setUp(() {
    when(layerRepository.getTree).thenAnswer(
      (_) async => const Result.success(
        HarnessTreeEntity(
          setups: [
            SetupNodeEntity(
              setup: HarnessSetupEntity(
                id: 'app_template',
                name: 'app_template',
                templateDirectory: '/code/app_template',
              ),
              groups: [],
              projects: [app],
            ),
          ],
          unassignedProjects: [library],
        ),
      ),
    );
    when(featureRepository.getFeatureMap).thenAnswer(
      (_) async => const Result.success(
        FeatureMapEntity(
          libraries: [
            FeatureLibraryEntity(project: library, features: [feature]),
          ],
          consumers: [],
        ),
      ),
    );
  });

  test(
    'given a project under a setup when asked for it then it names its setup and the packages it uses',
    () async {
      final answer = await controller.call({'name': 'app'});

      expect(answer.isError, isFalse);
      expect(answer.text, contains('"setup": "app_template"'));
      expect(answer.text, contains('"lib/feature_git"'));
    },
  );

  test(
    'given a library when asked for it then it lists the packages it ships',
    () async {
      final answer = await controller.call({'name': 'lib'});

      expect(
        answer.text,
        contains('"directory": "/code/lib/packages/feature_git"'),
      );
    },
  );

  test(
    'given an unknown name when asked for it then the agent is told to list the projects',
    () async {
      expect(
        () => controller.call({'name': 'nope'}),
        throwsA(isA<McpToolException>()),
      );
    },
  );
}
