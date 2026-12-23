import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ChatEarlierButtonWidget extends StatelessWidget {
  const ChatEarlierButtonWidget({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextButton.icon(
          onPressed: isLoading ? null : onPressed,
          icon: const Icon(Icons.history),
          label: Text(context.l10n.show_earlier_messages),
        ),
      ),
    );
  }
}
