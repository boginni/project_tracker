import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/external/datasources/app_settings_datasource.dart';

void main() {
  test(
    'given a machine setting and a shared one when saved then each goes to its own place and both are read',
    () async {
      final shared = InMemorySettingsDatasource();
      final machine = InMemorySettingsDatasource();
      final datasource = AppSettingsDatasource(
        sharedDatasource: shared,
        machineDatasource: machine,
        machineKeys: const {'trackerFolder'},
      );

      await datasource.write({
        'trackerFolder': '/repo/tracker',
        'themeMode': 'dark',
      });

      expect(machine.values, {'trackerFolder': '/repo/tracker'});
      expect(shared.values, {'themeMode': 'dark'});
      expect(await datasource.read(), {
        'trackerFolder': '/repo/tracker',
        'themeMode': 'dark',
      });

      await datasource.write({'trackerFolder': null});
      expect(machine.values, isEmpty);
    },
  );
}
