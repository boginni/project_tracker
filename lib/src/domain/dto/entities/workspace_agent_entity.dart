import '../enums/workspace_role_enum.dart';
import 'agent_brief_entity.dart';

/// An agent to start for a workspace: a new session, or [resumeSessionId]'s
/// session restored with new instructions.
class WorkspaceAgentEntity {
  final WorkspaceRoleEnum role;
  final String name;
  final AgentBriefEntity brief;
  final String? resumeSessionId;

  const WorkspaceAgentEntity({
    required this.role,
    required this.name,
    required this.brief,
    this.resumeSessionId,
  });
}
