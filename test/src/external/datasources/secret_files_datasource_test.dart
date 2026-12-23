import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/datasources/secret_files_datasource.dart';
import 'package:project_tracker/src/external/dto/models/records/secret_file_record.dart';

void main() {
  test('given a path that leaves the project when written then it throws and '
      'writes nothing', () async {
    final root = await Directory.systemTemp.createTemp('secret_files');
    addTearDown(() => root.delete(recursive: true));

    await expectLater(
      const SecretFilesDatasource().write(
        '${root.path}/app',
        const SecretFileRecord(path: '../outside.txt', bytes: [1]),
      ),
      throwsArgumentError,
    );
    expect(await File('${root.path}/outside.txt').exists(), isFalse);
  });
}
