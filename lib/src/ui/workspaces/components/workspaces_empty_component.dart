import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspacesEmptyComponent extends StatelessWidget {
  const WorkspacesEmptyComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.l10n.no_workspaces_yet_message,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
