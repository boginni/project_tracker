import 'package:flutter/material.dart';

class PrincipleTextField extends StatelessWidget {
  const PrincipleTextField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.minLines,
    required this.label,
    required this.hint,
    this.isMarkdown = true,
  });

  final TextEditingController controller;
  final bool enabled;
  final int minLines;
  final String label;
  final String hint;
  final bool isMarkdown;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      minLines: minLines,
      maxLines: null,
      style: isMarkdown
          ? Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontFamily: 'monospace',
              height: 1.5,
            )
          : null,
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
