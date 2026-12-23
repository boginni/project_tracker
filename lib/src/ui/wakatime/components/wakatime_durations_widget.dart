import 'package:flutter/material.dart';

import '../../../domain/dto/entities/wakatime_duration_entity.dart';

class WakaTimeDurationsWidget extends StatelessWidget {
  const WakaTimeDurationsWidget({
    super.key,
    required this.title,
    required this.durations,
  });

  final String title;
  final List<WakaTimeDurationEntity> durations;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final longest = durations.fold<double>(
      0,
      (longest, duration) =>
          duration.totalSeconds > longest ? duration.totalSeconds : longest,
    );

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(title, style: textTheme.titleMedium),

            for (final duration in durations)
              Row(
                spacing: 12,
                children: [
                  SizedBox(
                    width: 200,
                    child: Text(
                      duration.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: longest == 0 ? 0 : duration.totalSeconds / longest,
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: Text(
                      duration.text,
                      textAlign: TextAlign.end,
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
