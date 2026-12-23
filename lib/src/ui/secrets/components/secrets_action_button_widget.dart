import 'package:flutter/material.dart';

class SecretsActionButtonWidget extends StatelessWidget {
  const SecretsActionButtonWidget({
    super.key,
    required this.label,
    required this.isEnabled,
    required this.isRunning,
    required this.onPressed,
  });

  final String label;
  final bool isEnabled;
  final bool isRunning;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: isEnabled ? onPressed : null,
      child: isRunning
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
