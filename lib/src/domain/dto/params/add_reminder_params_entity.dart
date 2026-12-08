class AddReminderParamsEntity {
  final String projectName;
  final String text;
  final DateTime? dueAt;

  const AddReminderParamsEntity({
    required this.projectName,
    required this.text,
    this.dueAt,
  });
}
