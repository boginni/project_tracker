import '../enums/diff_line_kind_enum.dart';

class DiffLineEntity {
  final DiffLineKind kind;
  final String text;

  const DiffLineEntity({
    required this.kind,
    required this.text,
  });
}
