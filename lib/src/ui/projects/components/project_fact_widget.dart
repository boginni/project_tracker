import 'package:flutter/material.dart';

class ProjectFactWidget extends StatelessWidget {
  const ProjectFactWidget({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: color,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Icon(icon, size: 14, color: color),
        Text(text, style: style),
      ],
    );
  }
}
