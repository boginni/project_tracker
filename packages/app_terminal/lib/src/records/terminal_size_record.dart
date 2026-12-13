import 'package:flutter/foundation.dart';

@immutable
class TerminalSizeRecord {
  const TerminalSizeRecord({required this.columns, required this.rows});

  final int columns;
  final int rows;

  @override
  bool operator ==(Object other) =>
      other is TerminalSizeRecord &&
      other.columns == columns &&
      other.rows == rows;

  @override
  int get hashCode => Object.hash(columns, rows);
}
