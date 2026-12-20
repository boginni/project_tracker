import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import 'broadcast_project_tile_widget.dart';

class BroadcastSuccessComponent extends StatelessWidget {
  const BroadcastSuccessComponent({
    super.key,
    required this.projects,
    required this.selection,
    required this.targets,
    required this.messageController,
    required this.chatsOf,
    required this.onToggle,
    required this.onTargetSelected,
    required this.onSend,
  });

  final List<ProjectIdentityEntity> projects;
  final Set<String> selection;
  final Map<String, String> targets;
  final TextEditingController messageController;
  final List<AgentChatStore> Function(ProjectIdentityEntity project) chatsOf;
  final ValueSetter<String> onToggle;
  final void Function(String path, String? chatId) onTargetSelected;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];

              return BroadcastProjectTileWidget(
                key: ValueKey(project.path),
                project: project,
                chats: chatsOf(project),
                isSelected: selection.contains(project.path),
                targetChatId: targets[project.path],
                onToggle: () => onToggle(project.path),
                onTargetSelected: (chatId) =>
                    onTargetSelected(project.path, chatId),
              );
            },
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.enter): onSend,
                    const SingleActivator(LogicalKeyboardKey.numpadEnter):
                        onSend,
                  },
                  child: TextField(
                    controller: messageController,
                    autofocus: true,
                    minLines: 1,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: context.l10n.message_the_selected_projects,
                    ),
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: selection.isEmpty ? null : onSend,
                icon: const Icon(Icons.send),
                label: Text(context.l10n.send_to_x_projects(selection.length)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
