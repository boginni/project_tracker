import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SyncsEmptyComponent extends StatelessWidget {
  const SyncsEmptyComponent({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            context.l10n.a_sync_checks_projects_against_the_main_harness,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
