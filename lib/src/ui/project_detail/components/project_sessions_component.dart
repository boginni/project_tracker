import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/project_session_entity.dart';

class ProjectSessionsComponent extends StatelessWidget {
  const ProjectSessionsComponent({
    super.key,
    required this.sessions,
    required this.sessionsInApp,
    required this.onShow,
    required this.onResume,
  });

  final List<ProjectSessionEntity> sessions;
  final Set<String> sessionsInApp;
  final ValueSetter<ProjectSessionEntity> onShow;
  final ValueSetter<ProjectSessionEntity> onResume;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final format = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    final compact = NumberFormat.compact(
      locale: Localizations.localeOf(context).toLanguageTag(),
    );
    final sorted = [...sessions]
      ..sort((a, b) => (a.isLive == b.isLive) ? 0 : (a.isLive ? -1 : 1));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(context.l10n.claude_sessions, style: textTheme.titleMedium),
            if (sessions.isEmpty) Text(context.l10n.no_sessions_yet),
            for (final session in sorted)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  session.isLive ? Icons.smart_toy : Icons.history,
                  color: session.isLive
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                title: Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    if (session.lastActivityAt case final at?)
                      format.format(at.toLocal()),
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
                        onPressed: () => onResume(session),
                        child: Text(context.l10n.resume),
                      )
                    : sessionsInApp.contains(session.sessionId)
                    ? FilledButton.tonal(
                        onPressed: () => onShow(session),
                        child: Text(context.l10n.show),
                      )
                    : StatusChipWidget(
                        label: context.l10n.live_outside_the_app,
                        tone: StatusToneEnum.neutral,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
