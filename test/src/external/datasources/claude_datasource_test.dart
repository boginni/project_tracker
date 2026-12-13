import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/enums/claude_session_status_enum.dart';
import 'package:project_tracker/src/external/datasources/claude_datasource.dart';
import 'package:project_tracker/src/external/stores/claude_transcripts_store.dart';

void main() {
  late Directory claude;
  late ClaudeDatasource datasource;
  final since = DateTime(2026, 12, 1);

  String line(String requestId, int output, {String session = 'a'}) =>
      jsonEncode({
        'type': 'assistant',
        'requestId': requestId,
        'sessionId': session,
        'timestamp': '2026-12-06T12:00:00.000Z',
        'message': {
          'model': 'claude-opus-5-5',
          'usage': {
            'input_tokens': 1,
            'cache_creation_input_tokens': 2,
            'cache_read_input_tokens': 3,
            'output_tokens': output,
          },
        },
      });

  setUp(() {
    claude = Directory.systemTemp.createTempSync('claude_datasource_test');
    datasource = ClaudeDatasource(claude.path, store: ClaudeTranscriptsStore());
  });

  tearDown(() => claude.deleteSync(recursive: true));

  test(
    'given growing transcripts when reading twice then records are deduplicated and partial lines wait',
    () async {
      final transcript = File(p.join(claude.path, 'projects/-p/a.jsonl'))
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '${line('r1', 5)}\n${line('r1', 5)}\n{"type":"user"}\n'
          '${line('r2', 7).substring(0, 20)}',
        );
      File(p.join(claude.path, 'projects/-p/a/subagents/agent-x.jsonl'))
        ..createSync(recursive: true)
        ..writeAsStringSync('${line('r3', 11)}\n');

      final first = await datasource.usageRecords(since: since);
      expect(
        first.map((record) => record.usage.output),
        unorderedEquals([5, 11]),
      );

      transcript.writeAsStringSync(
        '${line('r1', 5)}\n${line('r1', 5)}\n{"type":"user"}\n${line('r2', 7)}\n',
      );

      final second = await datasource.usageRecords(since: since);
      expect(
        second.map((record) => record.usage.output),
        unorderedEquals([5, 7, 11]),
      );
      expect(second.first.usage.total, second.first.usage.output + 6);
    },
  );

  test(
    'given the session registry when listing then only live processes are kept',
    () async {
      void register(int pid, String status) =>
          File(p.join(claude.path, 'sessions/$pid.json'))
            ..createSync(recursive: true)
            ..writeAsStringSync(
              jsonEncode({
                'pid': pid,
                'sessionId': 's$pid',
                'cwd': '/p/x',
                'status': status,
                'name': 'x',
              }),
            );

      register(pid, 'busy');
      register(999999999, 'idle');

      final sessions = await datasource.liveSessions();

      expect(sessions, hasLength(1));
      expect(sessions.single.status, ClaudeSessionStatusEnum.busy);
      expect(sessions.single.parentPid, isNotNull);
    },
  );

  test(
    'given many newer agent runs when listing a project then the older conversations are still found',
    () async {
      void write(String id, String prompt, DateTime modified) {
        File(p.join(claude.path, 'projects/-p-app/$id.jsonl'))
          ..createSync(recursive: true)
          ..writeAsStringSync(
            '${jsonEncode({
              'type': 'user',
              'sessionId': id,
              'cwd': '/p/app',
              'message': {'content': prompt},
            })}\n',
          )
          ..setLastModifiedSync(modified);
      }

      for (var i = 0; i < 40; i++) {
        write('agent-$i', 'Harness sync', DateTime(2026, 12, 10, 0, i));
      }
      write('mine', 'add a page', DateTime(2026, 12, 1));

      final transcripts = await datasource.projectTranscripts(
        '/p/app',
        limit: 8,
        countsToLimit: (transcript) =>
            !transcript.firstPrompt.startsWith('Harness'),
      );

      expect(transcripts, hasLength(41));
      expect(transcripts.last.sessionId, 'mine');
    },
  );
}
