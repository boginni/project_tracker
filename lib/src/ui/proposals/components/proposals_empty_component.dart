import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ProposalsEmptyComponent extends StatelessWidget {
  const ProposalsEmptyComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          context.l10n.no_proposals_yet_message,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
