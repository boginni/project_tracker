import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth/routes/auth_action_route.dart';
import '../auth/routes/email_verification_route.dart';
import '../auth/routes/one_time_code_route.dart';
import '../auth/routes/password_recovery_route.dart';
import '../auth/routes/password_reset_route.dart';
import '../auth/routes/sign_in_route.dart';
import '../auth/routes/sign_up_route.dart';
import '../mcp/mcp_route.dart';
import '../group_detail/group_detail_route.dart';
import '../project_detail/project_detail_route.dart';
import '../shell/shell_route.dart';
import '../splash/splash_route.dart';
import '../terminal/terminal_dock_route.dart';

class AppRoutes {
  AppRoutes();

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: SplashRoute().toPath(),
      navigatorKey: navigatorKey,
      routes: [
        TerminalDockRoute(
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
              config: GroupDetailRouteConfig(),
            ),
            CustomGoRoute(
              config: McpRouteConfig(),
            ),
            CustomGoRoute(
              config: SignInRouteConfig(),
            ),
            CustomGoRoute(
              config: SignUpRouteConfig(),
            ),
            CustomGoRoute(
              config: PasswordRecoveryRouteConfig(),
            ),
            CustomGoRoute(
              config: PasswordResetRouteConfig(),
            ),
            CustomGoRoute(
              config: OneTimeCodeRouteConfig(),
            ),
            CustomGoRoute(
              config: EmailVerificationRouteConfig(),
            ),
            CustomGoRoute(
              config: AuthActionRouteConfig(),
            ),
          ],
        ),
      ],
    );
  }
}
