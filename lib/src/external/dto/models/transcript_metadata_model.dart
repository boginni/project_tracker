import 'dart:convert';

class TranscriptMetadataModel {
  final String sessionId;
  final String cwd;
  final String customTitle;
  final String aiTitle;
  final String firstPrompt;
  final DateTime? lastActivityAt;
  final int? contextTokens;

  const TranscriptMetadataModel({
    this.sessionId = '',
    this.cwd = '',
    this.customTitle = '',
    this.aiTitle = '',
    this.firstPrompt = '',
    this.lastActivityAt,
    this.contextTokens,
  });

  static final _timestamp = RegExp('"timestamp":"([^"]+)"');

  TranscriptMetadataModel withLines(List<String> lines) {
    final lastUsage = lines.lastIndexWhere(
      (line) =>
          line.contains('"usage"') &&
          line.contains('"type":"assistant"') &&
          !line.contains('"isSidechain":true'),
    );
    var metadata = this;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];

      metadata = i == lastUsage || metadata._needsDecoding(line)
          ? metadata._withLine(line)
          : metadata._withTimestampOf(line);
    }

    return metadata;
  }

  bool _needsDecoding(String line) =>
      sessionId.isEmpty ||
      cwd.isEmpty ||
      line.contains('"custom-title"') ||
      line.contains('"ai-title"') ||
      (firstPrompt.isEmpty && line.contains('"type":"user"'));

  TranscriptMetadataModel _withTimestampOf(String line) {
    final match = _timestamp.firstMatch(line);
    final timestamp = match == null ? null : DateTime.tryParse(match[1]!);
    final lastActivityAt = this.lastActivityAt;

    if (timestamp == null ||
        (lastActivityAt != null && !timestamp.isAfter(lastActivityAt))) {
      return this;
    }

    return TranscriptMetadataModel(
      sessionId: sessionId,
      cwd: cwd,
      customTitle: customTitle,
      aiTitle: aiTitle,
      firstPrompt: firstPrompt,
      lastActivityAt: timestamp,
      contextTokens: contextTokens,
    );
  }

  TranscriptMetadataModel _withLine(String line) {
    final Object? json;

    try {
      json = jsonDecode(line);
    } on FormatException {
      return this;
    }

    if (json is! Map<String, dynamic>) {
      return this;
    }

    final timestamp = DateTime.tryParse(json['timestamp'] as String? ?? '');
    final lastActivityAt = this.lastActivityAt;

    return TranscriptMetadataModel(
      sessionId: sessionId.isNotEmpty
          ? sessionId
          : json['sessionId'] as String? ?? '',
      cwd: cwd.isNotEmpty ? cwd : json['cwd'] as String? ?? '',
      customTitle: json['type'] == 'custom-title'
          ? json['customTitle'] as String? ?? customTitle
          : customTitle,
      aiTitle: json['type'] == 'ai-title'
          ? json['aiTitle'] as String? ?? aiTitle
          : aiTitle,
      firstPrompt: firstPrompt.isNotEmpty ? firstPrompt : _prompt(json),
      lastActivityAt:
          timestamp != null &&
              (lastActivityAt == null || timestamp.isAfter(lastActivityAt))
          ? timestamp
          : lastActivityAt,
      contextTokens: _contextTokens(json) ?? contextTokens,
    );
  }

  static int? _contextTokens(Map<String, dynamic> json) {
    if (json['type'] != 'assistant' || json['isSidechain'] == true) {
      return null;
    }

    final message = json['message'];
    final usage = message is Map<String, dynamic> ? message['usage'] : null;

    if (usage is! Map<String, dynamic>) {
      return null;
    }

    int count(String key) => (usage[key] as num?)?.toInt() ?? 0;

    final total =
        count('input_tokens') +
        count('cache_creation_input_tokens') +
        count('cache_read_input_tokens');

    return total > 0 ? total : null;
  }

  static String _prompt(Map<String, dynamic> json) {
    if (json['type'] != 'user' ||
        json['isSidechain'] == true ||
        json['isMeta'] == true) {
      return '';
    }

    final message = json['message'];
    final content = message is Map<String, dynamic> ? message['content'] : null;
    final text = switch (content) {
      final String text => text,
      final List<dynamic> blocks =>
        blocks
            .whereType<Map<String, dynamic>>()
            .where((block) => block['type'] == 'text')
            .map((block) => block['text'] as String? ?? '')
            .join(' '),
      _ => '',
    };
    final trimmed = text.trim();

    return trimmed.startsWith('<') ? '' : trimmed;
  }
}
