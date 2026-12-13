import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/channels/agent_chat_channel.dart';
import '../../domain/dto/entities/chat_event_entity.dart';
import '../../domain/dto/enums/chat_permission_mode_enum.dart';
import '../../domain/dto/params/start_agent_chat_params_entity.dart';
import '../../domain/repositories/agent_chat_repository.dart';
import '../channels/claude_chat_channel.dart';
import '../datasources/isolate_datasource.dart';
import '../datasources/claude_chat_datasource.dart';
import '../formats/claude_transcript_format.dart';

class ClaudeAgentChatRepositoryImpl implements AgentChatRepository {
  final ClaudeChatDatasource chatDatasource;
  final IsolateDatasource isolateDatasource;

  const ClaudeAgentChatRepositoryImpl(
    this.chatDatasource,
    this.isolateDatasource,
  );

  @override
  Future<Result<List<ChatEventEntity>>> history(String sessionId) async {
    try {
      final datasource = chatDatasource;

      return Result.success(
        await isolateDatasource.run(
          () async => const ClaudeTranscriptFormat().toEvents(
            await datasource.transcriptLines(sessionId),
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AgentChatChannel>> start(
    StartAgentChatParamsEntity params,
  ) async {
    try {
      final process = await chatDatasource.start(
        workingDirectory: params.workingDirectory,
        resumeSessionId: params.resumeSessionId,
        isAutoMode: params.permissionMode == ChatPermissionModeEnum.auto,
      );

      return Result.success(ClaudeChatChannel(process)..open());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
