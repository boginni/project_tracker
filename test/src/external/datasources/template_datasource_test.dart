import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/template_datasource.dart';

void main() {
  late Directory root;
  late String templateDirectory;
  late TemplateDatasource datasource;

  void write(String relativePath, String content) {
    File('$templateDirectory/$relativePath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('template_test');
    templateDirectory = '${root.path}/app_template';
    datasource = TemplateDatasource('${root.path}/projects');

    write('pubspec.yaml', 'name: app_template\n');
    write('lib/main.dart', "import 'package:app_template/x.dart';\n");
    write('CLAUDE.md', '# CLAUDE.md\n');
    write('ios/Runner.xcodeproj/project.pbxproj', 'com.example.appTemplate;');
    write('ios/Runner/Info.plist', '<string>App Template</string>');
    write(
      'android/app/src/main/kotlin/com/example/app_template/MainActivity.kt',
      'package com.example.app_template',
    );
    write('.env', 'SECRET=1');
    write('build/out.txt', 'x');
    write('.git/HEAD', 'x');
    write('packages/a/.dart_tool/x', 'x');
    File(
      '$templateDirectory/icon.png',
    ).writeAsBytesSync([0x89, 0x50, 0, 0x61, 0x70, 0x70]);
    File('${root.path}/group.md').writeAsStringSync('# Music group\n');
  });

  tearDown(() => root.deleteSync(recursive: true));

  String read(String path, String relativePath) =>
      File('$path/$relativePath').readAsStringSync();

  test(
    'given a template when creating then files are copied and renamed',
    () async {
      final path = await datasource.createFromTemplate(
        templateDirectory: templateDirectory,
        name: 'violin_app',
        extraClaudeMdPath: '${root.path}/group.md',
      );

      expect(path, '${root.path}/projects/violin_app');
      expect(read(path, 'pubspec.yaml'), 'name: violin_app\n');
      expect(read(path, 'lib/main.dart'), contains('package:violin_app/'));
      expect(
        read(path, 'ios/Runner.xcodeproj/project.pbxproj'),
        'com.example.violinApp;',
      );
      expect(
        read(path, 'ios/Runner/Info.plist'),
        '<string>Violin App</string>',
      );
      expect(
        read(
          path,
          'android/app/src/main/kotlin/com/example/violin_app/MainActivity.kt',
        ),
        'package com.example.violin_app',
      );
      expect(read(path, 'CLAUDE.md'), '# CLAUDE.md\n\n\n# Music group\n');
      expect(File('$path/icon.png').readAsBytesSync(), [
        0x89,
        0x50,
        0,
        0x61,
        0x70,
        0x70,
      ]);
      expect(File('$path/.env').existsSync(), isFalse);
      expect(Directory('$path/build').existsSync(), isFalse);
      expect(Directory('$path/packages/a/.dart_tool').existsSync(), isFalse);
      expect(File('$path/.git/HEAD').readAsStringSync(), isNot('x'));
    },
  );

  test(
    'given an existing folder when creating then it fails without touching it',
    () async {
      Directory('${root.path}/projects/violin_app').createSync(recursive: true);

      expect(
        () => datasource.createFromTemplate(
          templateDirectory: templateDirectory,
          name: 'violin_app',
        ),
        throwsA(isA<ProjectFolderAlreadyExistsFailure>()),
      );
    },
  );
}
