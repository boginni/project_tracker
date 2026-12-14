import 'package:flutter/material.dart';

class TerminalResizeHandleWidget extends StatelessWidget {
  const TerminalResizeHandleWidget({
    super.key,
    required this.onDrag,
    required this.onDragEnd,
  });

  final ValueSetter<double> onDrag;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => onDrag(-details.delta.dx),
        onHorizontalDragEnd: (details) => onDragEnd(),
        child: SizedBox(
          width: 6,
          child: Center(
            child: VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }
}
