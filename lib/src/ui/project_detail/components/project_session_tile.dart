import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/project_session_entity.dart';

class ProjectSessionTile extends StatelessWidget {
  const ProjectSessionTile({
    super.key,
    required this.session,
    required this.isInApp,
    required this.onShow,
    required this.onResume,
  });

  final ProjectSessionEntity session;
  final bool isInApp;
  final VoidCallback onShow;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final format = DateFormat.MMMd(locale).add_Hm();
    final compact = NumberFormat.compact(locale: locale);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        session.isLive ? Icons.smart_toy : Icons.history,
        color: session.isLive ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(
        session.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          if (session.lastActivityAt case final activityAt?)
            format.format(activityAt.toLocal()),
          if (session.contextTokens case final tokens?)
            context.l10n.x_context(compact.format(tokens)),
          if (session.firstPrompt.isNotEmpty &&
              session.firstPrompt != session.title)
            session.firstPrompt,
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: !session.isLive
          ? TextButton(
              onPressed: onResume,
              child: Text(context.l10n.resume),
            )
          : isInApp
          ? FilledButton.tonal(
              onPressed: onShow,
              child: Text(context.l10n.show),
            )
          : StatusChipWidget(
              label: context.l10n.live_outside_the_app,
              tone: StatusToneEnum.neutral,
            ),
    );
  }
}
