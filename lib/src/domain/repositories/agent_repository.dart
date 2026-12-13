import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/agents_overview_entity.dart';

abstract interface class AgentRepository {
  Future<Result<AgentsOverviewEntity>> getOverview();

  Stream<Result<AgentsOverviewEntity>> watchOverview();
}
