import 'package:feature_settings/feature_settings.dart';

// REFACTOR: a list setting belongs in feature_settings next to TextSettingEntity.
class ProjectNamesSettingEntity extends SettingEntity<List<String>> {
  const ProjectNamesSettingEntity(
    super.key, {
    super.defaultValue = const [],
    super.storageKey,
  });

  @override
  Object? encode(List<String> value) => value;

  @override
  List<String>? decode(Object stored) => stored is List
      ? [for (final name in stored) ?(name is String ? name : null)]
      : null;
}
