class AddTaskParamsEntity {
  final String projectName;
  final String title;
  final String description;

  const AddTaskParamsEntity({
    required this.projectName,
    required this.title,
    this.description = '',
  });
}
