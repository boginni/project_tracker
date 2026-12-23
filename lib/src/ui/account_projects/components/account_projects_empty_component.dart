import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class AccountProjectsEmptyComponent extends StatelessWidget {
  const AccountProjectsEmptyComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          const Icon(Icons.cloud_outlined, size: 40),
          Text(context.l10n.the_account_has_no_projects_yet),
        ],
      ),
    );
  }
}
