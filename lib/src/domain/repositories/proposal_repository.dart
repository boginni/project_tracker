import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/harness_proposal_entity.dart';
import '../dto/entities/proposal_detail_entity.dart';
import '../dto/params/add_proposal_params_entity.dart';
import '../dto/params/request_fixes_params_entity.dart';

abstract interface class ProposalRepository {
  Future<Result<List<HarnessProposalEntity>>> getProposals();

  Future<Result<ProposalDetailEntity>> getProposalDetail(String id);

  Future<Result<HarnessProposalEntity>> addProposal(
    AddProposalParamsEntity params,
  );

  Future<Result<ProposalDetailEntity>> requestFixes(
    RequestFixesParamsEntity params,
  );
}
