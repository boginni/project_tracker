import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/story_detail_controller.dart';
import 'controllers/story_detail_store.dart';
import 'pages/story_detail_page.dart';

class StoryDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'story';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return (params['workspace']?.isNotEmpty ?? false) &&
        (params['id']?.isNotEmpty ?? false);
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return StoryDetailRoute(
      workspaceId: params['workspace'],
      id: params['id'],
    );
  }
}

class StoryDetailRoute extends AppRoute {
  StoryDetailRoute({
    required this.workspaceId,
    required this.id,
  });

  final String? workspaceId;
  final String? id;

  late final store = StoryDetailStore();

  @override
  String toPath() => Uri(
    path: '/${StoryDetailRouteConfig.basePath}',
    queryParameters: {'workspace': ?workspaceId, 'id': ?id},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return StoryDetailPage(
      controller: StoryDetailController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        workspaceId: workspaceId,
        id: id,
        store: store,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
    );
  }
}
