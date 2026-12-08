import 'package:flutter/material.dart';

class TerminalResizeHandle extends StatelessWidget {
  const TerminalResizeHandle({
    super.key,
    required this.onDrag,
  });

  final ValueSetter<double> onDrag;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => onDrag(-details.delta.dx),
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
