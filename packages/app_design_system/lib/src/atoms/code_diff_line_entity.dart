import 'code_diff_line_type_enum.dart';

class CodeDiffLineEntity {
  const CodeDiffLineEntity({
    required this.type,
    required this.text,
  });

  final CodeDiffLineTypeEnum type;
  final String text;
}
