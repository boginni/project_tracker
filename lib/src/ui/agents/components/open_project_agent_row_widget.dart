import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import 'agent_status_widget.dart';

/// One of the two agents a card shows; tapping opens it in the agents drawer.
class OpenProjectAgentRowWidget extends StatelessWidget {
  const OpenProjectAgentRowWidget({
    super.key,
    required this.agent,
    required this.onOpen,
  });

  final AgentEntity agent;

  /// Null for an agent outside the app.
  final VoidCallback? onOpen;

  static const height = 36.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: height,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            spacing: 8,
            children: [
              AgentStatusWidget(status: agent.session.status),
              Expanded(
                child: Text(
                  agent.session.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onOpen == null)
                Text(
                  context.l10n.outside_the_app,
                  style: textTheme.labelSmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
