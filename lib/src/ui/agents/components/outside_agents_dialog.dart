import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/agent_entity.dart';
import 'agent_tile.dart';

class OutsideAgentsDialog extends StatelessWidget {
  const OutsideAgentsDialog({super.key, required this.agents});

  final List<AgentEntity> agents;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.agents_outside_the_app),
      content: SizedBox(
        width: 640,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: agents.length,
          itemBuilder: (context, index) {
            return AgentTile(
              agent: agents[index],
              isInApp: false,
              onOpen: null,
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.close),
        ),
      ],
    );
  }
}
