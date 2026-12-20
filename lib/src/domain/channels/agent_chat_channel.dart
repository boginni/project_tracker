import '../dto/entities/chat_event_entity.dart';

abstract interface class AgentChatChannel {
  int get pid;

  Stream<ChatEventEntity> get events;

  void send(String text);

  void answerPermission(
    String requestId, {
    required bool isAllowed,
    bool shouldRemember = false,
  });

  void setAutoMode({required bool isEnabled});

  void interrupt();

  void close();
}
