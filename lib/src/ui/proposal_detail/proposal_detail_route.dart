import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/proposal_detail_controller.dart';
import 'controllers/proposal_detail_store.dart';
import 'pages/proposal_detail_page.dart';

class ProposalDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'proposal';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['id']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return ProposalDetailRoute(id: params['id']);
  }
}

class ProposalDetailRoute extends AppRoute {
  ProposalDetailRoute({
    required this.id,
  });

  final String? id;

  late final store = ProposalDetailStore();

  @override
  String toPath() => Uri(
    path: '/${ProposalDetailRouteConfig.basePath}',
    queryParameters: {'id': ?id},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return ProposalDetailPage(
      controller: ProposalDetailController(
        AppDependencies.get(),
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
