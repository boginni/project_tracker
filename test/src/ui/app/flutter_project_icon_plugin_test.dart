import 'dart:convert';

import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/ui/app/flutter_project_icon_plugin.dart';

void main() {
  FileEntryEntity folder(String name) =>
      FileEntryEntity(path: '/p/$name', name: name, isFolder: true);

  testWidgets(
    'given project folders, one without an icon and one that can not be read '
    'when the folder is shown '
    'then each Flutter project gets its icon or the logo, and the rest none',
    (tester) async {
      final plugin = FlutterProjectIconPlugin(
        isFlutterProject: (path) async => switch (path) {
          '/p/denied' => throw StateError('Denied'),
          '/p/plain' => false,
          _ => true,
        },
        readIcon: (path) async => path == '/p/iconless'
            ? null
            : base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
                '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
              ),
      );
      await plugin.folderShown([
        for (final name in ['app', 'iconless', 'plain', 'denied']) folder(name),
      ]);
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));

      expect(plugin.icon(context, folder('app')), isA<Image>());
      expect(plugin.icon(context, folder('iconless')), isA<FlutterLogo>());
      expect(plugin.icon(context, folder('plain')), isNull);
      expect(plugin.icon(context, folder('denied')), isNull);
    },
  );
}
