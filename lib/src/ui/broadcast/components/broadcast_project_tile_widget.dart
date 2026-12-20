import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';

class BroadcastProjectTileWidget extends StatelessWidget {
  const BroadcastProjectTileWidget({
    super.key,
    required this.project,
    required this.chats,
    required this.isSelected,
    required this.targetChatId,
    required this.onToggle,
    required this.onTargetSelected,
  });

  final ProjectIdentityEntity project;
  final List<AgentChatStore> chats;
  final bool isSelected;
  final String? targetChatId;
  final VoidCallback onToggle;
  final ValueSetter<String?> onTargetSelected;

  @override
  Widget build(BuildContext context) {
    final icon = project.icon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: isSelected,
          onChanged: (_) => onToggle(),
          controlAffinity: ListTileControlAffinity.leading,
          secondary: SizedBox.square(
            dimension: 32,
            child: icon == null
                ? const Icon(Icons.folder_outlined)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image(image: BytesImage(icon), fit: BoxFit.contain),
                  ),
          ),
          title: Text(
            project.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: project.description.isEmpty
              ? null
              : Text(
                  project.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
        if (isSelected && chats.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(context.l10n.new_session),
                  selected: targetChatId == null,
                  onSelected: (_) => onTargetSelected(null),
                ),

                for (final chat in chats)
                  ChoiceChip(
                    label: Text(chat.title),
                    selected: targetChatId == chat.id,
                    onSelected: (_) => onTargetSelected(chat.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
