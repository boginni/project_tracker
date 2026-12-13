import '../dto/entities/chat_event_entity.dart';

abstract interface class AgentChatChannel {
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
