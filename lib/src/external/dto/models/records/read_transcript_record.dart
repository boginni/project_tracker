import '../transcript_metadata_model.dart';

class ReadTranscriptRecord {
  const ReadTranscriptRecord({
    required this.path,
    this.offset = 0,
    this.metadata = const TranscriptMetadataModel(),
  });

  final String path;
  final int offset;
  final TranscriptMetadataModel metadata;
}
