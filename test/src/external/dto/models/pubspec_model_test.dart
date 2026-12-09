import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/dto/models/pubspec_model.dart';

void main() {
  test(
    'given a pubspec with path and hosted dependencies when parsing then only path ones are kept, resolved from its folder',
    () {
      final pubspec = PubspecModel.fromYaml(
        '''
name: vaibe_piano
version: 1.0.0+1
dependencies:
  flutter:
    sdk: flutter
  file_selector: ^1.1.0
  sheet_music:
    path: ../music_lib/packages/sheet_music
dev_dependencies:
  app_lints:
    path: packages/app_lints
''',
        directory: '/p/vaibe_piano',
      );

      expect(pubspec.name, 'vaibe_piano');
      expect(pubspec.version, '1.0.0+1');
      expect(pubspec.pathDependencies, [
        '/p/music_lib/packages/sheet_music',
        '/p/vaibe_piano/packages/app_lints',
      ]);
    },
  );

  test('given an empty pubspec when parsing then every field is empty', () {
    final pubspec = PubspecModel.fromYaml('', directory: '/p/x');

    expect(pubspec.name, isEmpty);
    expect(pubspec.pathDependencies, isEmpty);
  });
}
