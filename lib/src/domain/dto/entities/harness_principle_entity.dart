import '../enums/principle_status_enum.dart';

class HarnessPrincipleEntity {
  final String id;
  final String title;
  final String statement;
  final String explanation;
  final String implementation;
  final String exceptions;
  final PrincipleStatusEnum status;
  final String? groupId;
  final int importance;
  final DateTime? createdAt;

  const HarnessPrincipleEntity({
    required this.id,
    required this.title,
    required this.statement,
    required this.explanation,
    required this.implementation,
    this.exceptions = '',
    this.status = PrincipleStatusEnum.active,
    this.groupId,
    this.importance = 50,
    this.createdAt,
  });

  @override
  bool operator ==(Object other) =>
      other is HarnessPrincipleEntity &&
      other.id == id &&
      other.title == title &&
      other.statement == statement &&
      other.explanation == explanation &&
      other.implementation == implementation &&
      other.exceptions == exceptions &&
      other.status == status &&
      other.groupId == groupId &&
      other.importance == importance &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    statement,
    explanation,
    implementation,
    exceptions,
    status,
    groupId,
    importance,
    createdAt,
  );
}
