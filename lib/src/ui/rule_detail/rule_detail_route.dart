import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/rule_detail_controller.dart';
import 'controllers/rule_detail_store.dart';
import 'pages/rule_detail_page.dart';

class RuleDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'rule';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['id']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return RuleDetailRoute(id: params['id']);
  }
}

class RuleDetailRoute extends AppRoute {
  RuleDetailRoute({
    required this.id,
  });

  final String? id;

  late final store = RuleDetailStore();

  @override
  String toPath() => Uri(
    path: '/${RuleDetailRouteConfig.basePath}',
    queryParameters: {
      'id': ?id,
    },
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return RuleDetailPage(
      controller: RuleDetailController(
        AppDependencies.get(),
        AppDependencies.get(),
        id: id,
        store: store,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
    );
  }
}
