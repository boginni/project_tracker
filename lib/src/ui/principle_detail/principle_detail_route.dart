import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/improve_writing_store.dart';
import 'controllers/principle_detail_controller.dart';
import 'controllers/principle_detail_store.dart';
import 'pages/principle_detail_page.dart';

class PrincipleDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'principle';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['id']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return PrincipleDetailRoute(id: params['id']);
  }
}

class PrincipleDetailRoute extends AppRoute {
  PrincipleDetailRoute({
    required this.id,
  });

  final String? id;

  late final store = PrincipleDetailStore();
  late final improveWritingStore = ImproveWritingStore();

  @override
  String toPath() => Uri(
    path: '/${PrincipleDetailRouteConfig.basePath}',
    queryParameters: {
      'id': ?id,
    },
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return PrincipleDetailPage(
      controller: PrincipleDetailController(
        AppDependencies.get(),
        AppDependencies.get(),
        id: id,
        store: store,
        improveWritingStore: improveWritingStore,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
    );
  }
}
