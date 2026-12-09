import '../enums/principle_status_enum.dart';

class SavePrincipleParamsEntity {
  final String id;
  final String title;
  final String statement;
  final String explanation;
  final String implementation;
  final String exceptions;
  final PrincipleStatusEnum status;
  final String? groupId;
  final int importance;

  const SavePrincipleParamsEntity({
    required this.id,
    required this.title,
    required this.statement,
    required this.explanation,
    required this.implementation,
    this.exceptions = '',
    required this.status,
    required this.groupId,
    required this.importance,
  });
}
