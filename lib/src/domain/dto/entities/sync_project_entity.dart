import 'claude_md_suggestion_entity.dart';
import 'sync_report_entity.dart';
import 'tracked_project_entity.dart';

class SyncProjectEntity {
  final TrackedProjectEntity project;
  final String reportFilePath;
  final SyncReportEntity? report;
  final List<String> baseFiles;
  final String claudeMdSuggestionPath;
  final ClaudeMdSuggestionEntity? claudeMdSuggestion;

  const SyncProjectEntity({
    required this.project,
    required this.reportFilePath,
    this.report,
    this.baseFiles = const [],
    this.claudeMdSuggestionPath = '',
    this.claudeMdSuggestion,
  });
}
