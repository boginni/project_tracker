import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/secrets_transfer_entity.dart';
import '../controllers/secrets_action_enum.dart';
import 'secrets_failure_text_widget.dart';
import 'secrets_transfer_tile.dart';

class SecretsResultsComponent extends StatelessWidget {
  const SecretsResultsComponent({
    super.key,
    required this.failure,
    required this.action,
    required this.transfers,
  });

  final Failure? failure;
  final SecretsActionEnum? action;
  final List<SecretsTransferEntity> transfers;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;
    final action = this.action;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          const Divider(height: 24),
          SecretsFailureTextWidget(failure: failure),
        ],
        if (action != null && transfers.isNotEmpty) ...[
          const Divider(height: 24),

          for (final transfer in transfers)
            SecretsTransferTile(transfer: transfer, action: action),
        ],
      ],
    );
  }
}
