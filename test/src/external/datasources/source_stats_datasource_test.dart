import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/external/datasources/source_stats_datasource.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('source_stats_test'));

  tearDown(() => root.deleteSync(recursive: true));

  void write(String relative, String content) {
    File(p.join(root.path, relative))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  test(
    'given source, generated and other files when counting then only hand-written source lines count',
    () async {
      write('lib/a.dart', 'a\nb\nc\n');
      write('lib/a.g.dart', 'x\nx\nx\nx\n');
      write('lib/b.freezed.dart', 'x\n');
      write('README.md', 'x\nx\n');
      write('build/c.dart', 'x\nx\n');
      write('android/app/src/Main.kt', 'k\n');

      final lines = await const SourceStatsDatasource().countSourceLines(
        root.path,
      );

      expect(lines, 4);
    },
  );

  test('given a missing folder when counting then it is zero', () async {
    final lines = await const SourceStatsDatasource().countSourceLines(
      p.join(root.path, 'missing'),
    );

    expect(lines, 0);
  });
}
