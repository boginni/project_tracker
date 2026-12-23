import 'package:feature_mcp/feature_mcp.dart';
import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../external/datasources/feature_map_datasource.dart';
import '../external/datasources/harness_datasource.dart';
import '../external/datasources/harness_history_datasource.dart';
import '../external/datasources/harness_tree_datasource.dart';
import '../external/datasources/isolate_datasource.dart';
import '../external/datasources/pubspec_datasource.dart';
import '../external/datasources/tracker_datasource.dart';
import '../external/repositories/feature_repository_impl.dart';
import '../external/repositories/harness_layer_repository_impl.dart';
import 'project_json_format.dart';
import 'project_tracker_mcp_settings_factory.dart';
import 'tools/get_project_tool_controller.dart';
import 'tools/list_features_tool_controller.dart';
import 'tools/list_projects_tool_controller.dart';

/// The MCP server's composition root: the app's own repositories, without Flutter.
class McpDependencies {
  const McpDependencies({required this.trackerDirectory});

  /// Absolute: the server runs from whichever project the agent works in.
  final String trackerDirectory;

  McpServerProgramController buildServer() {
    final tracker = TrackerDatasource(trackerDirectory);
    final history = HarnessHistoryDatasource(
      p.join(p.dirname(trackerDirectory), 'harness_history'),
    );
    final layerRepository = HarnessLayerRepositoryImpl(
      tracker,
      const HarnessDatasource(),
      HarnessTreeDatasource(tracker, const HarnessDatasource(), history),
    );
    final featureRepository = FeatureRepositoryImpl(
      FeatureMapDatasource(
        tracker,
        const PubspecDatasource(),
        const IsolateDatasource(),
      ),
    );
    const jsonFormat = ProjectJsonFormat();

    return McpServerProgramController(
      FileSystemDatasource.forThisPlatform(),
      HostPlatformDatasource.forThisPlatform(),
      settings: const ProjectTrackerMcpSettingsFactory().build(
        trackerDirectory: trackerDirectory,
      ),
      tools: [
        ListProjectsToolController(
          layerRepository,
          jsonFormat: jsonFormat,
        ),
        ListFeaturesToolController(
          featureRepository,
          jsonFormat: jsonFormat,
        ),
        GetProjectToolController(
          layerRepository,
          featureRepository,
          jsonFormat: jsonFormat,
        ),
      ],
    );
  }
}
