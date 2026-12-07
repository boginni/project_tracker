import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_proposal_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/proposal_detail_entity.dart';
import '../../domain/dto/entities/proposal_project_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/enums/rule_scope_kind_enum.dart';
import '../../domain/dto/params/add_proposal_params_entity.dart';
import '../../domain/dto/params/request_fixes_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../datasources/tracker_datasource.dart';
import '../dto/models/harness_proposal_model.dart';

class ProposalRepositoryImpl implements ProposalRepository {
  final TrackerDatasource trackerDatasource;

  const ProposalRepositoryImpl(this.trackerDatasource);

  @override
  Future<Result<List<HarnessProposalEntity>>> getProposals() async {
    try {
      final proposals = await trackerDatasource.getProposals();

      return Result.success(proposals.reversed.toList());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProposalDetailEntity>> getProposalDetail(String id) async {
    try {
      final detail = await _detail(id);

      if (detail == null) {
        return Result.failure(ProposalNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProposalDetailEntity>> requestFixes(
    RequestFixesParamsEntity params,
  ) async {
    try {
      final projects = await trackerDatasource.getProjects();

      for (final MapEntry(key: name, value: mode)
          in params.modeByProject.entries) {
        if (!projects.any((project) => project.name == name)) {
          return Result.failure(
            ProjectNotFoundFailure(name, StackTrace.current),
          );
        }

        await trackerDatasource.saveFixRequest(
          proposalId: params.proposalId,
          project: name,
          mode: mode,
        );
      }

      final detail = await _detail(params.proposalId);

      if (detail == null) {
        return Result.failure(
          ProposalNotFoundFailure(params.proposalId, StackTrace.current),
        );
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<ProposalDetailEntity?> _detail(String id) async {
    final proposal = await trackerDatasource.getProposal(id);

    if (proposal == null) {
      return null;
    }

    final projects = await trackerDatasource.getProjects();
    final groups = await trackerDatasource.getGroups();
    final fixes = await trackerDatasource.getFixes(id);

    return ProposalDetailEntity(
      proposal: proposal,
      projects: [
        for (final project in projects)
          ProposalProjectEntity(
            project: project,
            isInScope: _isInScope(proposal, project, groups),
            fixFilePath: trackerDatasource.fixFilePath(id, project.name),
            fix: fixes.where((fix) => fix.project == project.name).firstOrNull,
          ),
      ],
    );
  }

  bool _isInScope(
    HarnessProposalEntity proposal,
    TrackedProjectEntity project,
    List<ProjectGroupEntity> groups,
  ) {
    final group = groups.where((g) => g.id == project.groupId).firstOrNull;

    return switch (proposal.scopeKind) {
      RuleScopeKindEnum.all => true,
      RuleScopeKindEnum.setup =>
        (group?.setupId ?? project.setupId) == proposal.scopeId,
      RuleScopeKindEnum.group => project.groupId == proposal.scopeId,
    };
  }

  @override
  Future<Result<HarnessProposalEntity>> addProposal(
    AddProposalParamsEntity params,
  ) async {
    try {
      final document = await trackerDatasource.readTextFile(
        params.documentPath,
      );

      if (document == null) {
        return Result.failure(
          ProposalDocumentNotFoundFailure(
            params.documentPath,
            StackTrace.current,
          ),
        );
      }

      final existing = await trackerDatasource.getProposals();
      final number = existing
          .map((proposal) => int.tryParse(proposal.id.split('-').first) ?? 0)
          .fold(0, (highest, value) => value > highest ? value : highest);
      final slug = _slug(
        p.basenameWithoutExtension(params.documentPath.trim()),
      );
      final id = '${(number + 1).toString().padLeft(4, '0')}-$slug';

      await trackerDatasource.saveNewProposal(
        id: id,
        title: HarnessProposalModel.titleOf(document) ?? slug,
        document: document,
      );

      final saved = await trackerDatasource.getProposal(id);

      if (saved == null) {
        return Result.failure(ProposalNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(saved);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  String _slug(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');

    return slug.isEmpty ? 'proposal' : slug;
  }
}
