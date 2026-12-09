import 'diff_row.dart';

abstract interface class TextDiffer {
  List<DiffRow> diff(String oldText, String newText);
}
