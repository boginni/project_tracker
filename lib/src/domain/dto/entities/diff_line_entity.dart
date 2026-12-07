import '../enums/diff_line_kind_enum.dart';

class DiffLineEntity {
  final DiffLineKindEnum kind;
  final String text;

  const DiffLineEntity({
    required this.kind,
    required this.text,
  });
}
