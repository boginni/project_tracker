import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/version_detail_controller.dart';
import 'controllers/version_detail_store.dart';
import 'pages/version_detail_page.dart';

class VersionDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'version';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['hash']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return VersionDetailRoute(hash: params['hash']);
  }
}

class VersionDetailRoute extends AppRoute {
  VersionDetailRoute({
    required this.hash,
  });

  final String? hash;

  late final store = VersionDetailStore();

  @override
  String toPath() => Uri(
    path: '/${VersionDetailRouteConfig.basePath}',
    queryParameters: {'hash': ?hash},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return VersionDetailPage(
      controller: VersionDetailController(
        AppDependencies.get(),
        hash: hash,
        store: store,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
    );
  }
}
