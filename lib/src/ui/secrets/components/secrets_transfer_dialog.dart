import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/secrets_direction_enum.dart';
import '../controllers/secrets_store.dart';
import 'secrets_failure_text_widget.dart';
import 'secrets_transfer_tile.dart';

class SecretsTransferDialog extends StatelessWidget {
  const SecretsTransferDialog({super.key, required this.store});

  final SecretsStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final failure = store.failure;
        final title = switch (store.direction) {
          SecretsDirectionEnum.push => l10n.push_secrets,
          SecretsDirectionEnum.pull => l10n.pull_secrets,
        };

        final transfers = store.transfers;

        return AlertDialog(
          title: Text(title),
          scrollable: true,
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (store.isBusy) const LinearProgressIndicator(),
                if (failure != null) SecretsFailureTextWidget(failure: failure),

                for (final transfer in transfers)
                  SecretsTransferTile(
                    transfer: transfer,
                    direction: store.direction,
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: store.isBusy
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }
}
