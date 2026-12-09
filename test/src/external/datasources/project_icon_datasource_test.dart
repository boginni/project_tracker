import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/external/datasources/project_icon_datasource.dart';

void main() {
  late Directory project;
  const datasource = ProjectIconDatasource();

  void write(String relative, List<int> bytes) {
    File(p.join(project.path, relative))
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }

  setUp(() => project = Directory.systemTemp.createTempSync('icon_test'));

  tearDown(() => project.deleteSync(recursive: true));

  test(
    'given icons for several platforms when listing candidates then a root icon.png comes first, then Linux, then the Android icon the manifest names, macOS, web and Windows',
    () async {
      write('windows/runner/resources/app_icon.ico', [1]);
      write('web/icons/Icon-192.png', [1]);
      write(
        'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png',
        [1],
      );
      write(
        'android/app/src/main/AndroidManifest.xml',
        '<application android:icon="@mipmap/launcher_icon">'.codeUnits,
      );
      write('android/app/src/main/res/mipmap-hdpi/launcher_icon.png', [1]);
      write('android/app/src/main/res/mipmap-xxhdpi/launcher_icon.png', [1]);
      write('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png', [1]);
      write('linux/packaging/com.example.app.png', [1, 2, 3]);
      write('linux/runner/resources/app_icon.png', [1]);
      write('linux/flutter/ephemeral/icon.png', [1]);
      write('icon.png', [4]);

      expect(await datasource.iconCandidates(project.path), [
        'icon.png',
        'linux/runner/resources/app_icon.png',
        'linux/packaging/com.example.app.png',
        'android/app/src/main/res/mipmap-xxhdpi/launcher_icon.png',
        'android/app/src/main/res/mipmap-hdpi/launcher_icon.png',
        'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png',
        'web/icons/Icon-192.png',
        'windows/runner/resources/app_icon.ico',
      ]);
    },
  );

  test(
    'given no platform folders when listing candidates then there are none',
    () async {
      expect(await datasource.iconCandidates(project.path), isEmpty);
    },
  );
}
