import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/chat_settings_entity.dart';
import '../../../domain/dto/enums/chat_permission_mode_enum.dart';

class SettingsSuccessComponent extends StatelessWidget {
  const SettingsSuccessComponent({
    super.key,
    required this.chat,
    required this.isSaving,
    required this.onChatPermissionModeChanged,
  });

  final ChatSettingsEntity chat;
  final bool isSaving;
  final ValueSetter<ChatPermissionModeEnum> onChatPermissionModeChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Text(context.l10n.chats, style: textTheme.titleMedium),
                    Text(context.l10n.permissions_for_new_chats),
                    SegmentedButton<ChatPermissionModeEnum>(
                      segments: [
                        ButtonSegment(
                          value: ChatPermissionModeEnum.ask,
                          icon: const Icon(Icons.front_hand_outlined),
                          label: Text(context.l10n.ask_before_acting),
                        ),
                        ButtonSegment(
                          value: ChatPermissionModeEnum.auto,
                          icon: const Icon(Icons.bolt),
                          label: Text(context.l10n.auto_mode),
                        ),
                      ],
                      selected: {chat.permissionMode},
                      onSelectionChanged: isSaving
                          ? null
                          : (selection) =>
                                onChatPermissionModeChanged(selection.single),
                    ),
                    Text(
                      switch (chat.permissionMode) {
                        ChatPermissionModeEnum.ask =>
                          context.l10n.chats_ask_before_using_a_tool,
                        ChatPermissionModeEnum.auto =>
                          context.l10n.chats_start_in_auto_mode,
                      },
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
