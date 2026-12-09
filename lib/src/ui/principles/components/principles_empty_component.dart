import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class PrinciplesEmptyComponent extends StatelessWidget {
  const PrinciplesEmptyComponent({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              context.l10n.no_principles_yet,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              context.l10n.the_ideas_the_main_claude_md_is_built_on,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
