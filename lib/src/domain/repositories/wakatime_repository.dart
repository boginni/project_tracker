import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/wakatime_today_entity.dart';

abstract interface class WakaTimeRepository {
  Future<Result<WakaTimeTodayEntity>> getToday();

  Future<Result<void>> syncAgentActivity();

  Future<Result<void>> saveApiKey(String apiKey);
}
