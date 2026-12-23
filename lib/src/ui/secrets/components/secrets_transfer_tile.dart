import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/secrets_transfer_entity.dart';
import '../controllers/secrets_direction_enum.dart';
import 'secrets_failure_text_widget.dart';

class SecretsTransferTile extends StatelessWidget {
  const SecretsTransferTile({
    super.key,
    required this.transfer,
    required this.direction,
  });

  final SecretsTransferEntity transfer;
  final SecretsDirectionEnum direction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = transfer.failure;
    final count = transfer.fileCount;
    final done = switch (direction) {
      SecretsDirectionEnum.push => l10n.x_files_pushed(count),
      SecretsDirectionEnum.pull => l10n.x_files_pulled(count),
    };

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        failure == null ? Icons.check_circle_outline : Icons.error_outline,
      ),
      title: Text(transfer.projectName),
      subtitle: failure == null
          ? Text(done)
          : SecretsFailureTextWidget(failure: failure),
    );
  }
}
