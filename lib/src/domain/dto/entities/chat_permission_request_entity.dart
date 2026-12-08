class ChatPermissionRequestEntity {
  final String id;
  final String toolUseId;
  final String toolName;
  final String description;
  final bool canRemember;

  const ChatPermissionRequestEntity({
    required this.id,
    required this.toolUseId,
    required this.toolName,
    required this.description,
    required this.canRemember,
  });
}
