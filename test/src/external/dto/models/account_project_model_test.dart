import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/dto/models/account_project_model.dart';

void main() {
  test(
    'given a model when written and read back then nothing is lost',
    () {
      final model = AccountProjectModel(
        name: 'music_lib',
        remoteUrl: 'git@github.com:me/music_lib.git',
        setupId: 'app_template',
        groupId: 'music',
        savedAt: DateTime.utc(2026, 12, 23, 10),
      );

      final read = AccountProjectModel.fromFirestore({
        'name':
            'projects/p/databases/(default)/documents/users/u/projects/music_lib',
        'fields': model.toFirestore(),
      });

      expect(read.name, 'music_lib');
      expect(read.remoteUrl, 'git@github.com:me/music_lib.git');
      expect(read.setupId, 'app_template');
      expect(read.groupId, 'music');
      expect(read.savedAt, DateTime.utc(2026, 12, 23, 10));
    },
  );

  test(
    'given a document with missing or null fields when read then they read as empty',
    () {
      final read = AccountProjectModel.fromFirestore({
        'name':
            'projects/p/databases/(default)/documents/users/u/projects/smartpad',
        'fields': {
          'remoteUrl': {'nullValue': null},
          'setup': {'integerValue': '3'},
        },
      });

      expect(read.name, 'smartpad');
      expect(read.remoteUrl, isNull);
      expect(read.setupId, isNull);
      expect(read.toEntity().canBeCloned, isFalse);
    },
  );
}
