import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_mcp/feature_mcp.dart';
import 'package:feature_mcp_components/feature_mcp_components.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'app_mcp_texts.dart';

/// The MCP server agents in the other projects use: status, what it tells them, its tools, what they did.
class McpRouteConfig extends AppRouteConfig {
  static const basePath = 'mcp';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return McpRoute();
  }
}

class McpRoute extends AppRoute {
  McpRoute();

  late final store = McpConnectionStore();

  @override
  String toPath() => '/${McpRouteConfig.basePath}';

  @override
  Widget toScreen({Object? extra}) {
    final settings = AppDependencies.get<McpServerSettingsEntity>();
    final trackerDirectory = settings.programArguments.last;

    return Builder(
      builder: (context) {
        return McpConnectionPage(
          controller: McpConnectionController(
            AppDependencies.get(),
            store: store,
          ),
          texts: getAppMcpTexts(context),
          sharedFiles: [
            McpSharedFileEntity(
              label: context.l10n.tracker_folder_the_tools_read,
              path: trackerDirectory,
            ),
          ],
        );
      },
    );
  }
}
