import 'harness_proposal_entity.dart';
import 'proposal_project_entity.dart';

class ProposalDetailEntity {
  final HarnessProposalEntity proposal;
  final List<ProposalProjectEntity> projects;
  final String templatePath;

  const ProposalDetailEntity({
    required this.proposal,
    required this.projects,
    required this.templatePath,
  });
}
