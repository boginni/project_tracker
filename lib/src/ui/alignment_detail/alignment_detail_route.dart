import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/alignment_detail_controller.dart';
import 'controllers/alignment_detail_store.dart';
import 'pages/alignment_detail_page.dart';

class AlignmentDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'alignment';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['id']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return AlignmentDetailRoute(id: params['id']);
  }
}

class AlignmentDetailRoute extends AppRoute {
  AlignmentDetailRoute({
    required this.id,
  });

  final String? id;

  late final store = AlignmentDetailStore();

  @override
  String toPath() => Uri(
    path: '/${AlignmentDetailRouteConfig.basePath}',
    queryParameters: {'id': ?id},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return AlignmentDetailPage(
      controller: AlignmentDetailController(
        AppDependencies.get(),
        AppDependencies.get(),
        id: id,
        store: store,
      ),
    );
  }
}
