import '../enums/agent_session_status_enum.dart';
import '../enums/alignment_result_status_enum.dart';
import '../enums/alignment_verdict_enum.dart';
import 'agent_brief_entity.dart';
import 'alignment_entry_entity.dart';
import 'alignment_run_entity.dart';

class AlignmentDetailEntity {
  final AlignmentRunEntity run;
  final List<AlignmentEntryEntity> entries;
  final String procedurePath;
  final String procedure;
  final AgentBriefEntity agent;
  final AgentSessionStatusEnum? agentStatus;

  const AlignmentDetailEntity({
    required this.run,
    required this.entries,
    required this.procedurePath,
    required this.procedure,
    required this.agent,
    this.agentStatus,
  });

  int countOf(AlignmentVerdictEnum verdict) => entries
      .where(
        (entry) =>
            entry.result?.status == AlignmentResultStatusEnum.done &&
            entry.result?.verdict == verdict,
      )
      .length;

  int get pending => entries
      .where(
        (entry) =>
            entry.result == null ||
            entry.result?.status == AlignmentResultStatusEnum.requested,
      )
      .length;

  bool get isAgentStopped => pending > 0 && (agentStatus?.isStopped ?? false);

  int get failed => entries
      .where(
        (entry) => entry.result?.status == AlignmentResultStatusEnum.failed,
      )
      .length;
}
