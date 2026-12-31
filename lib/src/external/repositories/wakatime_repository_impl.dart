import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/wakatime_today_entity.dart';
import '../../domain/repositories/wakatime_repository.dart';
import '../datasources/wakatime_datasource.dart';
import '../dto/models/wakatime_today_model.dart';

class WakaTimeRepositoryImpl implements WakaTimeRepository {
  const WakaTimeRepositoryImpl(this.datasource);

  final WakaTimeDatasource datasource;

  @override
  Future<Result<WakaTimeTodayEntity>> getToday() async {
    try {
      final json = await datasource.readToday();

      return Result.success(WakaTimeTodayModel(json).toEntity());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> syncAgentActivity() async {
    try {
      return Result.success(await datasource.syncAgentActivity());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> saveApiKey(String apiKey) async {
    try {
      return Result.success(await datasource.saveApiKey(apiKey));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
