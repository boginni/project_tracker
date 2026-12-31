import 'package:feature_settings/feature_settings.dart';

/// Keeps [machineKeys] on this machine and the other settings in `tracker/`.
///
/// QUIRK: `tracker/` is shared between machines and can't say where it is.
class AppSettingsDatasource implements SettingsDatasource {
  const AppSettingsDatasource({
    required this.sharedDatasource,
    required this.machineDatasource,
    required this.machineKeys,
  });

  final SettingsDatasource sharedDatasource;
  final SettingsDatasource machineDatasource;
  final Set<String> machineKeys;

  @override
  Future<Map<String, Object>> read() async => {
    ...await sharedDatasource.read(),
    ...await machineDatasource.read(),
  };

  @override
  Future<void> write(Map<String, Object?> changes) async {
    final machineChanges = {...changes}
      ..removeWhere((key, _) => machineKeys.contains(key) == false);
    final sharedChanges = {...changes}
      ..removeWhere((key, _) => machineKeys.contains(key));

    if (machineChanges.isNotEmpty) {
      await machineDatasource.write(machineChanges);
    }

    if (sharedChanges.isNotEmpty) {
      await sharedDatasource.write(sharedChanges);
    }
  }
}
