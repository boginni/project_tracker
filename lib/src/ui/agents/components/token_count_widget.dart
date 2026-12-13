import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/dto/entities/token_usage_entity.dart';

class TokenCountWidget extends StatelessWidget {
  const TokenCountWidget({
    super.key,
    required this.usage,
    this.style,
  });

  final TokenUsageEntity usage;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.compact(
      locale: Localizations.localeOf(context).toLanguageTag(),
    );

    return Tooltip(
      message: context.l10n.input_x_cache_write_y_cache_read_z_output_w(
        format.format(usage.input),
        format.format(usage.cacheCreation),
        format.format(usage.cacheRead),
        format.format(usage.output),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: format.format(usage.total), style: style),
            TextSpan(
              text: '  ${context.l10n.x_output(format.format(usage.output))}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
