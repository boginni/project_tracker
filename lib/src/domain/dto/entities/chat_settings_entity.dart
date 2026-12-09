import '../enums/chat_permission_mode_enum.dart';

class ChatSettingsEntity {
  final ChatPermissionModeEnum permissionMode;

  const ChatSettingsEntity({this.permissionMode = ChatPermissionModeEnum.ask});
}
