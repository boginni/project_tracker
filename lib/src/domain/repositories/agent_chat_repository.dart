import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/chat_event_entity.dart';
import '../dto/params/start_agent_chat_params_entity.dart';

abstract interface class AgentChatRepository {
  Future<Result<AgentChatConnection>> start(StartAgentChatParamsEntity params);

  Future<Result<List<ChatEventEntity>>> history(String sessionId);
}

abstract interface class AgentChatConnection {
  Stream<ChatEventEntity> get events;

  void send(String text);

  void answerPermission(
    String requestId, {
    required bool allow,
    bool remember = false,
  });

  void setAutoMode({required bool enabled});

  void interrupt();

  void close();
}
