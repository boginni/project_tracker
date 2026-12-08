class ReminderEntity {
  final String id;
  final String text;
  final DateTime? dueAt;
  final bool isDone;
  final DateTime? createdAt;

  const ReminderEntity({
    required this.id,
    required this.text,
    this.dueAt,
    this.isDone = false,
    this.createdAt,
  });

  bool isDueBy(DateTime now) {
    final dueAt = this.dueAt;

    return !isDone && dueAt != null && !dueAt.isAfter(now);
  }
}
