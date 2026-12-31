import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';

class AccountProjectsFailureComponent extends StatelessWidget {
  const AccountProjectsFailureComponent({
    super.key,
    required this.failure,
    required this.onSignIn,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onSignIn;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = switch (failure) {
      SignedOutFailure() => Icons.account_circle_outlined,
      AccountNotConfiguredFailure() => Icons.cloud_off_outlined,
      AccountPermissionDeniedFailure() => Icons.lock_outline,
      _ => Icons.error_outline,
    };

    final message = switch (failure) {
      SignedOutFailure() => l10n.sign_in_to_keep_your_projects_in_your_account,
      AccountNotConfiguredFailure() => l10n.no_firebase_project_set_up_message,
      AccountPermissionDeniedFailure() =>
        l10n.firestore_refused_access_publish_the_rules_message,
      _ => l10n.could_not_load_the_accounts_projects,
    };

    final action = switch (failure) {
      SignedOutFailure() => FilledButton(
        onPressed: onSignIn,
        child: Text(l10n.sign_in),
      ),
      AccountNotConfiguredFailure() => null,
      _ => OutlinedButton(onPressed: onRetry, child: Text(l10n.try_again)),
    };

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Icon(icon, size: 40),
          Text(message, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    );
  }
}
