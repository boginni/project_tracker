import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_proposal_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/proposal_detail_entity.dart';
import '../../domain/dto/entities/proposal_project_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/dto/enums/harness_scope_kind_enum.dart';
import '../../domain/dto/params/add_proposal_params_entity.dart';
import '../../domain/dto/enums/proposal_status_enum.dart';
import '../../domain/dto/params/request_fixes_params_entity.dart';
import '../../domain/dto/params/save_proposal_document_params_entity.dart';
import '../../domain/dto/params/write_proposal_params_entity.dart';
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
      templatePath: trackerDatasource.proposalTemplatePath,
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
      HarnessScopeKindEnum.all => true,
      HarnessScopeKindEnum.setup =>
        (group?.setupId ?? project.setupId) == proposal.scopeId,
      HarnessScopeKindEnum.group => project.groupId == proposal.scopeId,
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

      final slug = _slug(
        p.basenameWithoutExtension(params.documentPath.trim()),
      );
      final id = await _nextId(slug);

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

  @override
  Future<Result<HarnessProposalEntity>> writeProposal(
    WriteProposalParamsEntity params,
  ) async {
    try {
      final title = params.title.trim();
      final id = await _nextId(_slug(title));
      final date = DateTime.now().toIso8601String().substring(0, 10);

      await trackerDatasource.saveNewProposal(
        id: id,
        title: title,
        document: '# $title\n\n**Date:** $date\n\n',
        status: ProposalStatusEnum.draft,
      );

      return await _saved(id);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessProposalEntity>> saveDocument(
    SaveProposalDocumentParamsEntity params,
  ) async {
    try {
      if (await trackerDatasource.getProposal(params.id) == null) {
        return Result.failure(
          ProposalNotFoundFailure(params.id, StackTrace.current),
        );
      }

      await trackerDatasource.saveProposalDocument(params.id, params.document);

      if (HarnessProposalModel.titleOf(params.document) case final title?) {
        await trackerDatasource.updateProposalJson(params.id, {
          'title': title,
        });
      }

      return await _saved(params.id);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessProposalEntity>> markReady(String id) async {
    try {
      if (await trackerDatasource.getProposal(id) == null) {
        return Result.failure(ProposalNotFoundFailure(id, StackTrace.current));
      }

      await trackerDatasource.updateProposalJson(id, {
        'status': ProposalStatusEnum.open.name,
      });

      return await _saved(id);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<HarnessProposalEntity>> _saved(String id) async {
    final saved = await trackerDatasource.getProposal(id);

    if (saved == null) {
      return Result.failure(ProposalNotFoundFailure(id, StackTrace.current));
    }

    return Result.success(saved);
  }

  Future<String> _nextId(String slug) async {
    final existing = await trackerDatasource.getProposals();
    final number = existing
        .map((proposal) => int.tryParse(proposal.id.split('-').first) ?? 0)
        .fold(0, (highest, value) => value > highest ? value : highest);

    return '${(number + 1).toString().padLeft(4, '0')}-$slug';
  }

  String _slug(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final short = slug.length > 48
        ? slug.substring(0, 48).replaceAll(RegExp(r'-+$'), '')
        : slug;

    return short.isEmpty ? 'proposal' : short;
  }
}
