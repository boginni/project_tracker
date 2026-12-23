import 'package:feature_file_picker/feature_file_picker.dart';

class ProjectFilePickerDatasource {
  const ProjectFilePickerDatasource(this.picker);

  final FilePicker picker;

  Future<String?> pickFile(String projectPath) async {
    final file = await picker.pickFile(initialDirectory: projectPath);

    return file?.path;
  }

  Future<String?> pickFolder(String projectPath) {
    return picker.pickDirectory(initialDirectory: projectPath);
  }
}
