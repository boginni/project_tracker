import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/rule_overview_entity.dart';

abstract interface class RuleRepository {
  Future<Result<List<RuleOverviewEntity>>> getRuleOverviews();

  Future<Result<RuleOverviewEntity>> getRuleOverview(String id);
}
