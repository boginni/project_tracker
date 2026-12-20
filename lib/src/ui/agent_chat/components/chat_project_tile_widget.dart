import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../domain/dto/entities/project_identity_entity.dart';

/// Which project a chat works in: its icon, name and description.
class ChatProjectTileWidget extends StatelessWidget {
  const ChatProjectTileWidget({
    super.key,
    required this.project,
    required this.workingDirectory,
    required this.fallbackTitle,
    this.trailing,
    this.subtitle,
    this.onTap,
  });

  final ProjectIdentityEntity? project;
  final String? workingDirectory;
  final String fallbackTitle;
  final Widget? trailing;
  final Widget? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final project = this.project;
    final workingDirectory = this.workingDirectory;
    final icon = project?.icon;
    final description = project?.description ?? '';
    final name =
        project?.name ??
        (workingDirectory == null
            ? fallbackTitle
            : p.basename(workingDirectory));

    return ListTile(
      onTap: onTap,
      leading: SizedBox.square(
        dimension: 36,
        child: icon == null
            ? const Icon(Icons.folder_outlined)
            : ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image(image: BytesImage(icon), fit: BoxFit.contain),
              ),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle:
          subtitle ??
          (description.isEmpty
              ? null
              : Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )),
      trailing: trailing,
    );
  }
}
