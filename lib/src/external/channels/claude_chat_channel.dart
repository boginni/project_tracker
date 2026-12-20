import '../../domain/channels/agent_chat_channel.dart';
import '../../domain/dto/entities/chat_event_entity.dart';
import '../datasources/claude_process_datasource.dart';
import '../formats/claude_stream_format.dart';

class ClaudeChatChannel implements AgentChatChannel {
  ClaudeChatChannel(this.process);

  final ClaudeProcessDatasource process;
  final _inputs = <String, Object?>{};
  var _requestCount = 0;
  int? _contextTokens;

  @override
  int get pid => process.pid;

  @override
  late final Stream<ChatEventEntity> events = _chatEvents();

  void open() {
    _sendRequest({'subtype': 'initialize'});
  }

  @override
  void send(String text) {
    _writeMessage({
      'type': 'user',
      'message': {'role': 'user', 'content': text},
      'parent_tool_use_id': null,
    });
  }

  @override
  void answerPermission(
    String requestId, {
    required bool isAllowed,
    bool shouldRemember = false,
  }) {
    final input = _inputs.remove(requestId);

    _answerRequest(
      requestId,
      isAllowed
          ? {
              'behavior': 'allow',
              'updatedInput': input,
              if (shouldRemember)
                'updatedPermissions': [
                  {'type': 'setMode', 'mode': 'auto', 'destination': 'session'},
                ],
            }
          : {'behavior': 'deny', 'message': 'The user denied this.'},
    );
  }

  @override
  void setAutoMode({required bool isEnabled}) {
    _sendRequest({
      'subtype': 'set_permission_mode',
      'mode': isEnabled ? 'auto' : 'default',
    });
  }

  @override
  void interrupt() {
    _sendRequest({'subtype': 'interrupt'});
  }

  @override
  void close() {
    process.kill();
  }

  Stream<ChatEventEntity> _chatEvents() async* {
    await for (final json in process.messages) {
      if (json['type'] == 'control_request') {
        _onControlRequest(json);
      }

      _contextTokens =
          const ClaudeStreamFormat().contextTokensOf(json) ?? _contextTokens;

      yield* Stream.fromIterable(
        const ClaudeStreamFormat().toEvents(
          json,
          contextTokens: _contextTokens,
        ),
      );
    }

    yield ChatClosedEventEntity(
      exitCode: await process.exitCode,
      errorOutput: await process.errorOutput,
    );
  }

  void _onControlRequest(Map<String, dynamic> json) {
    final id = json['request_id'] as String? ?? '';
    final request = json['request'];

    if (request is Map<String, dynamic> &&
        request['subtype'] == 'can_use_tool') {
      _inputs[id] = request['input'];
      return;
    }

    _writeMessage({
      'type': 'control_response',
      'response': {
        'subtype': 'error',
        'request_id': id,
        'error': 'Not supported by this host',
      },
    });
  }

  void _writeMessage(Map<String, Object?> message) {
    final writeResult = process.write(message);

    if (writeResult.isFailure) {
      close();
    }
  }

  void _sendRequest(Map<String, Object?> request) {
    _writeMessage({
      'type': 'control_request',
      'request_id': 'host-${_requestCount++}',
      'request': request,
    });
  }

  void _answerRequest(String requestId, Map<String, Object?> response) {
    _writeMessage({
      'type': 'control_response',
      'response': {
        'subtype': 'success',
        'request_id': requestId,
        'response': response,
      },
    });
  }
}
