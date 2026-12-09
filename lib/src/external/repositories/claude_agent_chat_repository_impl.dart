import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/chat_event_entity.dart';
import '../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../domain/dto/params/start_agent_chat_params_entity.dart';
import '../../domain/repositories/agent_chat_repository.dart';
import '../datasources/background_runner.dart';
import '../datasources/claude_chat_datasource.dart';
import '../dto/models/claude_stream_event_model.dart';
import '../dto/models/claude_transcript_model.dart';

class ClaudeAgentChatRepositoryImpl implements AgentChatRepository {
  final ClaudeChatDatasource chatDatasource;
  final BackgroundRunner backgroundRunner;

  const ClaudeAgentChatRepositoryImpl(
    this.chatDatasource,
    this.backgroundRunner,
  );

  @override
  Future<Result<List<ChatEventEntity>>> history(String sessionId) async {
    try {
      final datasource = chatDatasource;

      return Result.success(
        await backgroundRunner.run(
          () async => ClaudeTranscriptModel.toEvents(
            await datasource.transcriptLines(sessionId),
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AgentChatConnection>> start(
    StartAgentChatParamsEntity params,
  ) async {
    try {
      final process = await chatDatasource.start(
        workingDirectory: params.workingDirectory,
        resumeSessionId: params.resumeSessionId,
        isAutoMode: params.permissionMode == ChatPermissionModeEnum.auto,
      );

      return Result.success(ClaudeChatConnection(process)..open());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}

class ClaudeChatConnection implements AgentChatConnection {
  ClaudeChatConnection(this.process);

  final ClaudeChatProcess process;
  final _inputs = <String, Object?>{};
  var _requestCount = 0;
  int? _contextTokens;

  @override
  late final Stream<ChatEventEntity> events = _events();

  void open() {
    _request({'subtype': 'initialize'});
  }

  @override
  void send(String text) {
    process.write({
      'type': 'user',
      'message': {'role': 'user', 'content': text},
      'parent_tool_use_id': null,
    });
  }

  @override
  void answerPermission(
    String requestId, {
    required bool allow,
    bool remember = false,
  }) {
    final input = _inputs.remove(requestId);

    _respond(
      requestId,
      allow
          ? {
              'behavior': 'allow',
              'updatedInput': input,
              if (remember)
                'updatedPermissions': [
                  {'type': 'setMode', 'mode': 'auto', 'destination': 'session'},
                ],
            }
          : {'behavior': 'deny', 'message': 'The user denied this.'},
    );
  }

  @override
  void setAutoMode({required bool enabled}) {
    _request({
      'subtype': 'set_permission_mode',
      'mode': enabled ? 'auto' : 'default',
    });
  }

  @override
  void interrupt() {
    _request({'subtype': 'interrupt'});
  }

  @override
  void close() {
    process.kill();
  }

  Stream<ChatEventEntity> _events() async* {
    await for (final json in process.messages) {
      if (json['type'] == 'control_request') {
        _onControlRequest(json);
      }

      _contextTokens =
          ClaudeStreamEventModel.contextTokensOf(json) ?? _contextTokens;

      yield* Stream.fromIterable(
        ClaudeStreamEventModel.toEvents(json, contextTokens: _contextTokens),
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

    process.write({
      'type': 'control_response',
      'response': {
        'subtype': 'error',
        'request_id': id,
        'error': 'Not supported by this host',
      },
    });
  }

  void _request(Map<String, Object?> request) {
    process.write({
      'type': 'control_request',
      'request_id': 'host-${_requestCount++}',
      'request': request,
    });
  }

  void _respond(String requestId, Map<String, Object?> response) {
    process.write({
      'type': 'control_response',
      'response': {
        'subtype': 'success',
        'request_id': requestId,
        'response': response,
      },
    });
  }
}
