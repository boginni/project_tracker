import '../enums/fix_mode_enum.dart';

class RequestFixesParamsEntity {
  final String proposalId;
  final Map<String, FixModeEnum> modeByProject;

  const RequestFixesParamsEntity({
    required this.proposalId,
    required this.modeByProject,
  });
}
