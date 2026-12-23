import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';

class SecretsFailureTextWidget extends StatelessWidget {
  const SecretsFailureTextWidget({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = switch (failure) {
      SecretsKeyNotChosenFailure() =>
        l10n.choose_a_secrets_key_in_the_settings_first,
      SecretsKeyUnreadableFailure() => l10n.the_secrets_key_file_cannot_be_read,
      NoSecretsFolderFailure() => l10n.no_files_in_its_secrets_folder,
      NoSavedSecretsFailure() => l10n.no_secrets_saved_for_it,
      SecretsWrongKeyFailure() => l10n.encrypted_with_another_key,
      SignedOutFailure() => l10n.sign_in_to_keep_your_projects_in_your_account,
      AccountNotConfiguredFailure() => l10n.no_firebase_project_set_up_message,
      _ => l10n.unknown_error,
    };

    return Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }
}
