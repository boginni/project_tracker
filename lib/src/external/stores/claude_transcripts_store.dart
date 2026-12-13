import '../../domain/dto/entities/usage_record_entity.dart';
import '../dto/models/records/read_transcript_record.dart';

/// What was read from Claude's transcripts and how far, so that each poll reads
/// only what was written since the last.
class ClaudeTranscriptsStore {
  final Map<String, int> offsets = {};
  final Map<String, UsageRecordEntity> usageByRequest = {};
  final Map<String, ReadTranscriptRecord> transcriptByPath = {};
}
