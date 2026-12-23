import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../controllers/agent_chat_store.dart';
import '../entities/chat_activity_enum.dart';
import 'chat_activity_chip_widget.dart';
import 'chat_rename_field_widget.dart';

class AgentChatCardWidget extends StatelessWidget {
  const AgentChatCardWidget({
    super.key,
    required this.chat,
    required this.onOpen,
    required this.onClose,
    required this.onStartRenaming,
    required this.onRename,
    required this.onCancelRenaming,
  });

  /// Lines the latest line always takes, so cards keep one height.
  static const latestLineCount = 2;

  final AgentChatStore chat;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final VoidCallback onStartRenaming;
  final VoidCallback onRename;
  final VoidCallback onCancelRenaming;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: chat,
      builder: (context, child) {
        final theme = Theme.of(context);
        final activity = chat.activity;
        final isWorking = activity == ChatActivityEnum.working;
        final project = chat.project;
        final icon = project?.icon;
        final workingDirectory = chat.workingDirectory;
        final name =
            project?.name ??
            (workingDirectory == null
                ? chat.title
                : p.basename(workingDirectory));
        final latestStyle = theme.textTheme.bodySmall;
        final latestHeight =
            MediaQuery.textScalerOf(
              context,
            ).scale(latestStyle?.fontSize ?? 12) *
            (latestStyle?.height ?? 1.34) *
            latestLineCount;

        return Card(
          clipBehavior: Clip.antiAlias,
          color: isWorking ? theme.colorScheme.primaryContainer : null,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  SizedBox.square(
                    dimension: 36,
                    child: icon == null
                        ? const Icon(Icons.folder_outlined)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image(
                              image: BytesImage(icon),
                              fit: BoxFit.contain,
                            ),
                          ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        if (chat.isRenaming)
                          ChatRenameFieldWidget(
                            controller: chat.renameController,
                            onRename: onRename,
                            onCancel: onCancelRenaming,
                          )
                        else
                          Row(
                            spacing: 8,
                            children: [
                              ChatActivityChipWidget(activity: activity),
                              Flexible(
                                child: Text(
                                  chat.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                              IconButton(
                                tooltip: context.l10n.rename,
                                visualDensity: VisualDensity.compact,
                                iconSize: 16,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 24,
                                  height: 24,
                                ),
                                onPressed: onStartRenaming,
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                        SizedBox(
                          height: latestHeight,
                          child: Text(
                            chat.latestLine,
                            maxLines: latestLineCount,
                            overflow: TextOverflow.ellipsis,
                            style: latestStyle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.close,
                    visualDensity: VisualDensity.compact,
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
