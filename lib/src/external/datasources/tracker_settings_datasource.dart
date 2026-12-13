import 'package:feature_settings/feature_settings.dart';

import 'tracker_datasource.dart';

class TrackerSettingsDatasource implements SettingsDatasource {
  final TrackerDatasource datasource;

  const TrackerSettingsDatasource(this.datasource);

  @override
  Future<Map<String, Object>> read() => datasource.getAppSettings();

  @override
  Future<void> write(Map<String, Object?> changes) =>
      datasource.saveAppSettings(changes);
}
