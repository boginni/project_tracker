import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class FeaturesEmptyComponent extends StatelessWidget {
  const FeaturesEmptyComponent({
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
            context.l10n.no_libraries_tracked_yet,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
