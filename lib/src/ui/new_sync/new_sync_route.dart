import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/new_sync_controller.dart';
import 'controllers/new_sync_store.dart';
import 'pages/new_sync_page.dart';

class NewSyncRouteConfig extends AppRouteConfig {
  static const basePath = 'new-sync';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return NewSyncRoute();
  }
}

class NewSyncRoute extends AppRoute {
  NewSyncRoute();

  late final store = NewSyncStore();

  @override
  String toPath() => '/${NewSyncRouteConfig.basePath}';

  @override
  Widget toScreen({Object? extra}) {
    return NewSyncPage(
      controller: NewSyncController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
    );
  }
}
