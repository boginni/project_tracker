import '../../../domain/dto/entities/reminder_entity.dart';

class ReminderModel extends ReminderEntity {
  const ReminderModel({
    required super.id,
    required super.text,
    super.dueAt,
    super.isDone,
    super.createdAt,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      dueAt: DateTime.tryParse(json['dueAt'] as String? ?? ''),
      isDone: json['done'] == true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  static Map<String, dynamic> toJson(ReminderEntity reminder) {
    return {
      'id': reminder.id,
      'text': reminder.text,
      'dueAt': ?reminder.dueAt?.toIso8601String(),
      'done': reminder.isDone,
      'createdAt': ?reminder.createdAt?.toIso8601String(),
    };
  }
}
