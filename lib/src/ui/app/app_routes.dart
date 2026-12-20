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
import '../alignment_detail/alignment_detail_route.dart';
import '../project_detail/project_detail_route.dart';
import '../proposal_detail/proposal_detail_route.dart';
import '../new_sync/new_sync_route.dart';
import '../principle_detail/principle_detail_route.dart';
import '../shell/shell_route.dart';
import '../story_detail/story_detail_route.dart';
import '../workspace_board/workspace_board_route.dart';
import '../splash/splash_route.dart';
import '../terminal/terminal_dock_route.dart';
import '../version_detail/version_detail_route.dart';
import '../sync_detail/sync_detail_route.dart';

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
              config: PrincipleDetailRouteConfig(),
            ),
            CustomGoRoute(
              config: VersionDetailRouteConfig(),
            ),
            CustomGoRoute(
              config: ProposalDetailRouteConfig(),
            ),
            CustomGoRoute(
              config: SyncDetailRouteConfig(),
            ),
            CustomGoRoute(
              config: NewSyncRouteConfig(),
            ),
            CustomGoRoute(
              config: AlignmentDetailRouteConfig(),
            ),
            CustomGoRoute(
              config: WorkspaceBoardRouteConfig(),
            ),
            CustomGoRoute(
              config: StoryDetailRouteConfig(),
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
