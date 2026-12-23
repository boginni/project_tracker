import 'package:feature_settings/feature_settings.dart';

// REFACTOR: a map setting belongs in feature_settings next to TextSettingEntity.
class ChatNamesSettingEntity extends SettingEntity<Map<String, String>> {
  const ChatNamesSettingEntity(
    super.key, {
    super.defaultValue = const {},
    super.storageKey,
  });

  @override
  Object? encode(Map<String, String> value) => value;

  @override
  Map<String, String>? decode(Object stored) => stored is Map
      ? {
          for (final entry in stored.entries)
            if (entry.key case final String sessionId)
              if (entry.value case final String name) sessionId: name,
        }
      : null;
}
