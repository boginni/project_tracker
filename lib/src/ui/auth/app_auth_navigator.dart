import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../shell/shell_route.dart';
import 'routes/email_verification_route.dart';
import 'routes/one_time_code_route.dart';
import 'routes/password_recovery_route.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';

class AppAuthNavigator implements AuthNavigator {
  const AppAuthNavigator();

  @override
  void openSignIn(BuildContext context) {
    _closeDialogs(context);
    context.pushRoute(SignInRoute());
  }

  @override
  void openSignUp(BuildContext context) => context.pushRoute(SignUpRoute());

  @override
  void openPasswordRecovery(BuildContext context) =>
      context.pushRoute(PasswordRecoveryRoute());

  @override
  void openOneTimeCode(BuildContext context) =>
      context.pushRoute(OneTimeCodeRoute());

  @override
  void openEmailVerification(BuildContext context) {
    _closeDialogs(context);
    context.pushRoute(EmailVerificationRoute());
  }

  /// Back to the page the account was opened from, keeping its state.
  @override
  void openHome(BuildContext context, AuthUserEntity user) {
    final navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      context.goToRoute(ShellRoute());
    }
  }

  /// The settings dialog sits above the pages, in the root navigator.
  void _closeDialogs(BuildContext context) {
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route is! PopupRoute);
  }
}
