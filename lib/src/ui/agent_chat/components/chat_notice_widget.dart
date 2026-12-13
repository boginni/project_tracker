import 'package:flutter/material.dart';

class ChatNoticeWidget extends StatelessWidget {
  const ChatNoticeWidget({
    super.key,
    required this.text,
    required this.isError,
  });

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          color: isError ? colorScheme.error : colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
