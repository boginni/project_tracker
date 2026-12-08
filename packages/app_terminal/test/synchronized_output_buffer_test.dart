import 'package:app_terminal/app_terminal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('given plain output when added then all of it is ready', () {
    final buffer = SynchronizedOutputBuffer()
      ..add('hello ')
      ..add('world');

    expect(buffer.isHolding, isFalse);
    expect(buffer.takeReady(), 'hello world');
  });

  test(
    'given a synchronized update when it has not ended then only what came before is ready',
    () {
      final buffer = SynchronizedOutputBuffer()
        ..add('before\x1b[?2026h\x1b[Hframe');

      expect(buffer.takeReady(), 'before');
      expect(buffer.isHolding, isTrue);

      buffer.add(' rest\x1b[?2026lafter');

      expect(buffer.takeReady(), '\x1b[Hframe restafter');
      expect(buffer.isHolding, isFalse);
    },
  );

  test(
    'given markers split across chunks when added then they are still recognised',
    () {
      final buffer = SynchronizedOutputBuffer()
        ..add('a\x1b[?20')
        ..add('26hframe\x1b[?2026')
        ..add('lb');

      expect(buffer.takeReady(), 'aframeb');
    },
  );

  test(
    'given a chunk ending in a lone escape when added then it is kept for the next one',
    () {
      final buffer = SynchronizedOutputBuffer()..add('red\x1b');

      expect(buffer.takeReady(), 'red');

      buffer.add('[31m');

      expect(buffer.takeReady(), '\x1b[31m');
    },
  );

  test(
    'given an update that never ends when taking all then everything comes out',
    () {
      final buffer = SynchronizedOutputBuffer()..add('x\x1b[?2026hhalf');

      expect(buffer.takeAll(), 'xhalf');
      expect(buffer.isHolding, isFalse);
    },
  );
}
