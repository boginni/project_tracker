import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class GroupDetailEmptyComponent extends StatelessWidget {
  const GroupDetailEmptyComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(context.l10n.group_not_found));
  }
}
