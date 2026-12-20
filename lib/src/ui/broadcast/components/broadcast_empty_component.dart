import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class BroadcastEmptyComponent extends StatelessWidget {
  const BroadcastEmptyComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(context.l10n.no_projects_tracked_yet));
  }
}
