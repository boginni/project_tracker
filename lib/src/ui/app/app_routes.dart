import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../project_detail/project_detail_route.dart';
import '../proposal_detail/proposal_detail_route.dart';
import '../rule_detail/rule_detail_route.dart';
import '../shell/shell_routes.dart';
import '../splash/splash_route.dart';
import '../version_detail/version_detail_route.dart';

class AppRoutes {
  AppRoutes();

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: SplashRoute().toPath(),
      navigatorKey: navigatorKey,
      routes: [
        CustomGoRoute(
          config: SplashRouteConfig(),
        ),
        CustomGoRoute(
          config: ShellRouteConfig(),
        ),
        CustomGoRoute(
          config: ProjectDetailRouteConfig(),
        ),
        CustomGoRoute(
          config: RuleDetailRouteConfig(),
        ),
        CustomGoRoute(
          config: VersionDetailRouteConfig(),
        ),
        CustomGoRoute(
          config: ProposalDetailRouteConfig(),
        ),
      ],
    );
  }
}
