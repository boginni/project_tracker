class AccountProjectEntity {
  const AccountProjectEntity({
    required this.name,
    this.remoteUrl,
    this.setupId,
    this.groupId,
    this.localPath,
    this.isTracked = false,
    this.isSaved = false,
    this.savedAt,
  });

  final String name;
  final String? remoteUrl;
  final String? setupId;
  final String? groupId;
  final String? localPath;
  final bool isTracked;
  final bool isSaved;
  final DateTime? savedAt;

  bool get isOnThisMachine => localPath != null;

  bool get canBeCloned => remoteUrl != null && isOnThisMachine == false;

  bool get canBeAdded => canBeCloned && isTracked == false;
}
