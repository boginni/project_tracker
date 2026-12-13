import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/run_settings_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/flutter_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/project_run_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

class _MockFlutterDatasource extends Mock implements FlutterDatasource {}

void main() {
  test(
    'given a default device, an override and a non-Flutter project when building run targets then each uses its device',
    () async {
      final tracker = _MockTrackerDatasource();
      final flutter = _MockFlutterDatasource();
      when(tracker.getSettings).thenAnswer(
        (_) async => const RunSettingsEntity(defaultDevice: 'linux'),
      );
      when(tracker.getProjects).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(name: 'app', path: '/p/app'),
          TrackedProjectEntity(
            name: 'violin',
            path: '/p/violin',
            runDevice: 'R58M',
          ),
          TrackedProjectEntity(name: 'server', path: '/p/server'),
        ],
      );
      when(
        () => flutter.isFlutterProject('/p/server'),
      ).thenAnswer((_) async => false);
      when(
        () => flutter.isFlutterProject('/p/app'),
      ).thenAnswer((_) async => true);
      when(
        () => flutter.isFlutterProject('/p/violin'),
      ).thenAnswer((_) async => true);
      when(() => flutter.hasEnvFile('/p/app')).thenAnswer((_) async => true);
      when(
        () => flutter.hasEnvFile('/p/violin'),
      ).thenAnswer((_) async => false);

      final targets = (await ProjectRunRepositoryImpl(
        tracker,
        flutter,
      ).runTargets(['app', 'violin', 'server'])).success;

      expect(targets.map((t) => (t.projectName, t.command)), [
        ('app', "flutter run -d 'linux' --dart-define-from-file=.env"),
        ('violin', "flutter run -d 'R58M'"),
      ]);
    },
  );
}
