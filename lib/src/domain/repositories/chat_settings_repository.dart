import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/chat_settings_entity.dart';

abstract interface class ChatSettingsRepository {
  Future<Result<ChatSettingsEntity>> getChatSettings();

  Future<Result<ChatSettingsEntity>> saveChatSettings(
    ChatSettingsEntity settings,
  );
}
