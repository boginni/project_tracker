import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/alignment_detail_entity.dart';
import '../dto/entities/alignment_plan_entity.dart';
import '../dto/params/start_alignment_params_entity.dart';

abstract interface class AlignmentRepository {
  Future<Result<List<AlignmentDetailEntity>>> getAlignments();

  Future<Result<AlignmentDetailEntity>> getAlignment(String id);

  Future<Result<AlignmentPlanEntity>> planAlignment(
    StartAlignmentParamsEntity params,
  );

  Future<Result<AlignmentDetailEntity>> startAlignment(
    StartAlignmentParamsEntity params,
  );
}
