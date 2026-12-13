import 'diff_row_type_enum.dart';

class DiffRowEntity {
  const DiffRowEntity({
    required this.type,
    this.left,
    this.right,
    this.leftNumber,
    this.rightNumber,
  });

  final DiffRowTypeEnum type;
  final String? left;
  final String? right;
  final int? leftNumber;
  final int? rightNumber;
}
