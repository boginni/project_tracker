import 'proposal_fix_entity.dart';
import 'tracked_project_entity.dart';

class ProposalProjectEntity {
  final TrackedProjectEntity project;
  final bool isInScope;
  final String fixFilePath;
  final ProposalFixEntity? fix;

  const ProposalProjectEntity({
    required this.project,
    required this.isInScope,
    required this.fixFilePath,
    this.fix,
  });
}
