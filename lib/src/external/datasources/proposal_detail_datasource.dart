import '../../domain/dto/entities/harness_proposal_entity.dart';
import '../../domain/dto/entities/proposal_detail_entity.dart';
import '../../domain/dto/entities/proposal_project_entity.dart';
import 'isolate_datasource.dart';
import 'tracker_datasource.dart';

/// A proposal with how each project is doing with it.
class ProposalDetailDatasource {
  const ProposalDetailDatasource(
    this.trackerDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<HarnessProposalEntity>> getProposals() =>
      isolateDatasource.run(trackerDatasource.getProposals);

  Future<ProposalDetailEntity?> getDetail(String id) =>
      isolateDatasource.run(() => _readDetail(id));

  Future<ProposalDetailEntity?> _readDetail(String id) async {
    final proposal = await trackerDatasource.getProposal(id);

    if (proposal == null) {
      return null;
    }

    final projects = await trackerDatasource.getProjects();
    final groups = await trackerDatasource.getGroups();
    final fixes = await trackerDatasource.getFixes(id);

    return ProposalDetailEntity(
      proposal: proposal,
      templatePath: trackerDatasource.proposalTemplatePath,
      projects: [
        for (final project in projects)
          ProposalProjectEntity(
            project: project,
            isInScope: proposal.appliesTo(project, groups),
            fixFilePath: trackerDatasource.fixFilePath(id, project.name),
            fix: fixes.where((fix) => fix.project == project.name).firstOrNull,
          ),
      ],
    );
  }
}
