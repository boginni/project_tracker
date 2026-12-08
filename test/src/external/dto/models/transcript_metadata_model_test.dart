import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/dto/models/transcript_metadata_model.dart';

void main() {
  test(
    'given transcript lines when reading metadata then it keeps the first prompt and the latest titles and time',
    () {
      final metadata = const TranscriptMetadataModel().withLines([
        jsonEncode({
          'type': 'user',
          'sessionId': 's1',
          'cwd': '/p/app',
          'timestamp': '2026-12-07T10:00:00.000Z',
          'message': {'content': '<command-name>/clear</command-name>'},
        }),
        jsonEncode({
          'type': 'user',
          'sessionId': 's1',
          'timestamp': '2026-12-07T10:01:00.000Z',
          'message': {
            'content': [
              {'type': 'text', 'text': 'Fix the tuner'},
            ],
          },
        }),
        jsonEncode({'type': 'custom-title', 'customTitle': 'app · Claude'}),
        jsonEncode({'type': 'ai-title', 'aiTitle': 'Tuner fix'}),
        jsonEncode({
          'type': 'user',
          'timestamp': '2026-12-07T10:05:00.000Z',
          'message': {'content': 'and the tests'},
        }),
        'not json',
      ]);

      expect(metadata.sessionId, 's1');
      expect(metadata.cwd, '/p/app');
      expect(metadata.firstPrompt, 'Fix the tuner');
      expect(metadata.customTitle, 'app · Claude');
      expect(metadata.aiTitle, 'Tuner fix');
      expect(metadata.lastActivityAt, DateTime.utc(2026, 12, 7, 10, 5));
    },
  );

  test(
    "given assistant turns and a subagent turn when reading metadata then the context is the last main turn's input and cache",
    () {
      String assistant(int input, int cacheRead, {bool sidechain = false}) =>
          jsonEncode({
            'type': 'assistant',
            'sessionId': 's1',
            'cwd': '/p/app',
            'isSidechain': sidechain,
            'timestamp': '2026-12-07T10:00:00.000Z',
            'message': {
              'usage': {
                'input_tokens': input,
                'cache_creation_input_tokens': 100,
                'cache_read_input_tokens': cacheRead,
                'output_tokens': 50,
              },
            },
          });

      final metadata = const TranscriptMetadataModel().withLines([
        assistant(10, 1000),
        assistant(20, 5000),
        assistant(30, 90000, sidechain: true),
      ]);
      final next = metadata.withLines([
        jsonEncode({
          'type': 'user',
          'timestamp': '2026-12-07T10:09:00.000Z',
          'message': {'content': 'next'},
        }),
      ]);

      expect(metadata.contextTokens, 20 + 100 + 5000);
      expect(next.contextTokens, 20 + 100 + 5000);
      expect(next.lastActivityAt, DateTime.utc(2026, 12, 7, 10, 9));
    },
  );
}
