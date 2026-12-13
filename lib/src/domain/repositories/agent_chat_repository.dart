import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../channels/agent_chat_channel.dart';
import '../dto/entities/chat_event_entity.dart';
import '../dto/params/start_agent_chat_params_entity.dart';

abstract interface class AgentChatRepository {
  Future<Result<AgentChatChannel>> start(StartAgentChatParamsEntity params);

  Future<Result<List<ChatEventEntity>>> history(String sessionId);
}
