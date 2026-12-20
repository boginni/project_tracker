import 'dart:io';
import 'dart:math';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:path/path.dart' as p;

import '../../domain/dto/enums/agent_session_status_enum.dart';
import '../formats/json_object_format.dart';

const _startGracePeriod = Duration(minutes: 2);

class AgentSessionDatasource {
  final String configuredDirectory;

  const AgentSessionDatasource(this.configuredDirectory);

  String get claudeDirectory => configuredDirectory.isNotEmpty
      ? configuredDirectory
      : p.join(Platform.environment['HOME'] ?? '', '.claude');

  String newSessionId() {
    final random = Random.secure();
    final bytes = [for (var i = 0; i < 16; i++) random.nextInt(256)];

    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<AgentSessionStatusEnum> status(
    String? sessionId, {
    DateTime? startedAt,
  }) async {
    if (sessionId == null || sessionId.isEmpty) {
      return AgentSessionStatusEnum.untracked;
    }

    if (await _liveStatus(sessionId) case final live?) {
      return live;
    }

    if (await _hasTranscript(sessionId)) {
      return AgentSessionStatusEnum.ended;
    }

    final isStarting =
        startedAt != null &&
        DateTime.now().difference(startedAt) < _startGracePeriod;

    return isStarting
        ? AgentSessionStatusEnum.working
        : AgentSessionStatusEnum.neverStarted;
  }

  Future<String> fingerprint() async {
    final directory = Directory(p.join(claudeDirectory, 'sessions'));

    if (await directory.exists() == false) {
      return '';
    }

    final entries = <String>[];

    await for (final file in directory.list()) {
      if (file is! File || file.path.endsWith('.json') == false) {
        continue;
      }

      final pid = p.basenameWithoutExtension(file.path);
      final stat = await file.stat();
      final isAlive = await Directory('/proc/$pid').exists();

      entries.add('$pid:${stat.modified.millisecondsSinceEpoch}:$isAlive');
    }

    return (entries..sort()).join(',');
  }

  Future<AgentSessionStatusEnum?> _liveStatus(String sessionId) async {
    final directory = Directory(p.join(claudeDirectory, 'sessions'));

    if (await directory.exists() == false) {
      return null;
    }

    await for (final file in directory.list()) {
      if (file is! File || file.path.endsWith('.json') == false) {
        continue;
      }

      final readResult = await _readSession(file);

      if (readResult.isFailure ||
          readResult.success['sessionId'] != sessionId) {
        continue;
      }

      final session = readResult.success;

      if (await Directory('/proc/${session['pid']}').exists() == false) {
        return null;
      }

      return session['status'] == 'busy'
          ? AgentSessionStatusEnum.working
          : AgentSessionStatusEnum.waiting;
    }

    return null;
  }

  Future<Result<Map<String, dynamic>>> _readSession(File file) async {
    try {
      return const JsonObjectFormat().read(await file.readAsString());
    } on FileSystemException catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<bool> _hasTranscript(String sessionId) async {
    final projects = Directory(p.join(claudeDirectory, 'projects'));

    if (await projects.exists() == false) {
      return false;
    }

    await for (final folder in projects.list()) {
      if (folder is Directory &&
          await File(p.join(folder.path, '$sessionId.jsonl')).exists()) {
        return true;
      }
    }

    return false;
  }
}
