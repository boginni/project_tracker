import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_proposal_entity.dart';
import '../../domain/dto/entities/proposal_detail_entity.dart';
import '../../domain/dto/params/add_proposal_params_entity.dart';
import '../../domain/dto/enums/proposal_status_enum.dart';
import '../../domain/dto/params/request_fixes_params_entity.dart';
import '../../domain/dto/params/save_proposal_document_params_entity.dart';
import '../../domain/dto/params/write_proposal_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../datasources/proposal_detail_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../dto/models/harness_proposal_model.dart';
import '../formats/tracker_id_format.dart';

class ProposalRepositoryImpl implements ProposalRepository {
  final TrackerDatasource trackerDatasource;
  final ProposalDetailDatasource proposalDetailDatasource;

  const ProposalRepositoryImpl(
    this.trackerDatasource,
    this.proposalDetailDatasource,
  );

  @override
  Future<Result<List<HarnessProposalEntity>>> getProposals() async {
    try {
      final proposals = await proposalDetailDatasource.getProposals();

      return Result.success(proposals.reversed.toList());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProposalDetailEntity>> getProposalDetail(String id) async {
    try {
      final detail = await proposalDetailDatasource.getDetail(id);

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

      for (final projectMode in params.modeByProject.entries) {
        final name = projectMode.key;
        final mode = projectMode.value;

        if (projects.any((project) => project.name == name) == false) {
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

      final detail = await proposalDetailDatasource.getDetail(
        params.proposalId,
      );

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

      final slug = const TrackerIdFormat().slug(
        p.basenameWithoutExtension(params.documentPath.trim()),
        fallback: 'proposal',
      );
      final id = const TrackerIdFormat().next(
        [
          for (final proposal in await trackerDatasource.getProposals())
            proposal.id,
        ],
        slug,
      );

      await trackerDatasource.saveNewProposal(
        id: id,
        title: HarnessProposalModel.titleOf(document) ?? slug,
        document: document,
      );

      final savedProposal = await trackerDatasource.getProposal(id);

      if (savedProposal == null) {
        return Result.failure(ProposalNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(savedProposal);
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
      final id = const TrackerIdFormat().next(
        [
          for (final proposal in await trackerDatasource.getProposals())
            proposal.id,
        ],
        const TrackerIdFormat().slug(title, fallback: 'proposal'),
      );
      final date = DateTime.now().toIso8601String().substring(0, 10);

      await trackerDatasource.saveNewProposal(
        id: id,
        title: title,
        document: '# $title\n\n**Date:** $date\n\n',
        status: ProposalStatusEnum.draft,
      );

      final savedProposal = await trackerDatasource.getProposal(id);

      return savedProposal == null
          ? Result.failure(
              ProposalNotFoundFailure(id, StackTrace.current),
            )
          : Result.success(savedProposal);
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

      final savedProposal = await trackerDatasource.getProposal(params.id);

      return savedProposal == null
          ? Result.failure(
              ProposalNotFoundFailure(params.id, StackTrace.current),
            )
          : Result.success(savedProposal);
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

      final savedProposal = await trackerDatasource.getProposal(id);

      return savedProposal == null
          ? Result.failure(
              ProposalNotFoundFailure(id, StackTrace.current),
            )
          : Result.success(savedProposal);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
