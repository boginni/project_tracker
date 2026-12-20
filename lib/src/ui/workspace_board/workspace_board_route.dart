import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/add_story_store.dart';
import 'controllers/workspace_board_controller.dart';
import 'controllers/workspace_board_store.dart';
import 'pages/workspace_board_page.dart';

class WorkspaceBoardRouteConfig extends AppRouteConfig {
  static const basePath = 'workspace';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['id']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceBoardRoute(id: params['id']);
  }
}

class WorkspaceBoardRoute extends AppRoute {
  WorkspaceBoardRoute({
    required this.id,
  });

  final String? id;

  late final store = WorkspaceBoardStore();
  late final addStoryStore = AddStoryStore();

  @override
  String toPath() => Uri(
    path: '/${WorkspaceBoardRouteConfig.basePath}',
    queryParameters: {'id': ?id},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceBoardPage(
      controller: WorkspaceBoardController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        id: id,
        store: store,
        addStoryStore: addStoryStore,
      ),
    );
  }
}
