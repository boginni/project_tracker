import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import '../../../domain/dto/enums/agent_session_status_enum.dart';

class SyncAgentStatusWidget extends StatelessWidget {
  const SyncAgentStatusWidget({
    super.key,
    required this.status,
  });

  final AgentSessionStatusEnum status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Text(
      switch (status) {
        AgentSessionStatusEnum.waiting =>
          context.l10n.agent_waiting_in_its_terminal,
        AgentSessionStatusEnum.ended =>
          context.l10n.agent_ended_before_writing_its_results,
        AgentSessionStatusEnum.neverStarted =>
          context.l10n.agent_never_started_start_again,
        AgentSessionStatusEnum.untracked || AgentSessionStatusEnum.working =>
          context.l10n.no_agent_recorded_for_this_run,
      },
      style: TextStyle(
        color: status.isStopped ? colorScheme.error : colorScheme.tertiary,
      ),
    );
  }
}
