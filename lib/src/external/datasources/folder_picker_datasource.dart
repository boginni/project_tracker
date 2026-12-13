import 'dart:io';

import 'package:feature_file_picker/feature_file_picker.dart';

class FolderPickerDatasource {
  final FilePicker picker;
  final String projectsDirectory;

  const FolderPickerDatasource(this.picker, this.projectsDirectory);

  Future<String?> pickFolder() async => picker.pickDirectory(
    initialDirectory: (await Directory(projectsDirectory).exists())
        ? projectsDirectory
        : null,
  );
}
