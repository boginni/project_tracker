import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/chat_settings_entity.dart';
import '../../domain/repositories/chat_settings_repository.dart';
import '../datasources/tracker_datasource.dart';

class ChatSettingsRepositoryImpl implements ChatSettingsRepository {
  final TrackerDatasource datasource;

  const ChatSettingsRepositoryImpl(this.datasource);

  @override
  Future<Result<ChatSettingsEntity>> getChatSettings() async {
    try {
      return Result.success(await datasource.getChatSettings());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ChatSettingsEntity>> saveChatSettings(
    ChatSettingsEntity settings,
  ) async {
    try {
      await datasource.saveChatSettings(settings);

      return Result.success(settings);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
