import '../enums/fix_mode_enum.dart';
import '../enums/fix_status_enum.dart';

class ProposalFixEntity {
  final String project;
  final FixModeEnum mode;
  final FixStatusEnum status;
  final String summary;
  final DateTime? updatedAt;

  const ProposalFixEntity({
    required this.project,
    required this.mode,
    required this.status,
    this.summary = '',
    this.updatedAt,
  });
}
