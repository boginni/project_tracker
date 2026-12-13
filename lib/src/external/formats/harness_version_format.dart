import '../../domain/dto/entities/harness_version_entity.dart';

class HarnessVersionFormat {
  const HarnessVersionFormat();

  static const recordSeparator = '\x1e';
  static const fieldSeparator = '\x1f';
  static const format = '%x1e%H%x1f%aI%x1f%s';

  List<HarnessVersionEntity> parseLog(String output) {
    return [
      for (final record in output.split(recordSeparator)) ?_parseRecord(record),
    ];
  }

  HarnessVersionEntity? _parseRecord(String record) {
    final lines = record.trim().split('\n');
    final fields = lines.first.split(fieldSeparator);

    if (fields.length < 3) {
      return null;
    }

    return HarnessVersionEntity(
      hash: fields[0],
      date: DateTime.tryParse(fields[1])?.toLocal() ?? DateTime(1970),
      message: fields.sublist(2).join(fieldSeparator),
      paths: [
        for (final line in lines.skip(1))
          if (line.trim().isNotEmpty) line.trim(),
      ],
    );
  }
}
