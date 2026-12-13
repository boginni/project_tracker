import 'diff_row_entity.dart';

abstract interface class TextDiffFormat {
  List<DiffRowEntity> diff(String oldText, String newText);
}
