import '../enums/claude_md_suggestion_status_enum.dart';

class ClaudeMdSuggestionEntity {
  final String current;
  final String suggested;
  final String summary;
  final ClaudeMdSuggestionStatusEnum status;

  const ClaudeMdSuggestionEntity({
    required this.current,
    required this.suggested,
    this.summary = '',
    this.status = ClaudeMdSuggestionStatusEnum.pending,
  });

  bool get isPending => status == ClaudeMdSuggestionStatusEnum.pending;
}
