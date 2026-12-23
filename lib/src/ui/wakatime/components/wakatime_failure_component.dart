import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/tracker_failures.dart';

class WakaTimeFailureComponent extends StatelessWidget {
  const WakaTimeFailureComponent({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(
            failure is WakaTimeNotInstalledFailure
                ? context.l10n.wakatime_cli_not_found_at_x(failure.path)
                : failure.toString(),
          ),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(context.l10n.try_again),
          ),
        ],
      ),
    );
  }
}
