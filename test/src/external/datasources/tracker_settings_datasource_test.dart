import 'dart:convert';
import 'dart:io';

import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/enums/chat_permission_mode_enum.dart';
import 'package:project_tracker/src/domain/settings/project_tracker_settings.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_settings_datasource.dart';

void main() {
  late Directory tracker;
  late File settingsFile;

  setUp(() async {
    tracker = await Directory.systemTemp.createTemp('tracker_settings');
    settingsFile = File(p.join(tracker.path, 'settings.json'));
  });

  tearDown(() => tracker.delete(recursive: true));

  test('given settings the app already had when others change '
      'then they are read and kept, and cleared ones leave the file', () async {
    await settingsFile.writeAsString(
      '{ "runDevice": "linux", "chatPermissionMode": "auto" }',
    );
    final settings = Settings(
      TrackerSettingsDatasource(TrackerDatasource(tracker.path)),
      plugins: const [AppearanceSettings(), ProjectTrackerSettings()],
    );

    await settings.load();
    expect(
      settings.get(ProjectTrackerSettings.chatPermissionMode),
      ChatPermissionModeEnum.auto,
    );

    settings
      ..set(AppearanceSettings.themeMode, ThemeModeEnum.dark)
      ..set(AppearanceSettings.language, 'pt');
    await settings.flush();
    settings.set(AppearanceSettings.language, null);
    await settings.flush();

    expect(jsonDecode(await settingsFile.readAsString()), {
      'runDevice': 'linux',
      'chatPermissionMode': 'auto',
      'themeMode': 'dark',
    });
  });
}
