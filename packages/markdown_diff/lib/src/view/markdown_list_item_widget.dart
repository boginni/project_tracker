import 'package:flutter/material.dart';

class MarkdownListItemWidget extends StatelessWidget {
  const MarkdownListItemWidget({
    super.key,
    required this.indent,
    required this.marker,
    required this.child,
  });

  final int indent;
  final Widget marker;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 6.0 + indent * 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 20, child: Center(child: marker)),
          const SizedBox(width: 4),
          Expanded(child: child),
        ],
      ),
    );
  }
}
