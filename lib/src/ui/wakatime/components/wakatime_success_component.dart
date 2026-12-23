import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/wakatime_today_entity.dart';
import 'wakatime_durations_widget.dart';

class WakaTimeSuccessComponent extends StatelessWidget {
  const WakaTimeSuccessComponent({super.key, required this.today});

  final WakaTimeTodayEntity today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l10n.today, style: textTheme.labelLarge),
        Text(
          today.total.text.isEmpty ? '0 secs' : today.total.text,
          style: textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.agents_time_is_sent_to_wakatime_message,
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        if (today.categories.isNotEmpty)
          WakaTimeDurationsWidget(
            title: l10n.categories,
            durations: today.categories,
          ),
        const SizedBox(height: 12),
        if (today.projects.isNotEmpty)
          WakaTimeDurationsWidget(
            title: l10n.projects,
            durations: today.projects,
          ),
      ],
    );
  }
}
