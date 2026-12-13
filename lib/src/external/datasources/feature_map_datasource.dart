import '../../domain/dto/entities/feature_map_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import 'isolate_datasource.dart';
import 'pubspec_datasource.dart';
import 'tracker_datasource.dart';
import '../dto/models/records/feature_map_project_record.dart';
import '../formats/feature_map_format.dart';

/// Which project uses which feature package.
class FeatureMapDatasource {
  const FeatureMapDatasource(
    this.trackerDatasource,
    this.pubspecDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final PubspecDatasource pubspecDatasource;
  final IsolateDatasource isolateDatasource;

  Future<FeatureMapEntity> getFeatureMap() =>
      isolateDatasource.run(_readFeatureMap);

  Future<FeatureMapEntity> _readFeatureMap() async => FeatureMapFormat(
    projects: [
      for (final project in await trackerDatasource.getProjects())
        await _readProject(project),
    ],
  ).toEntity();

  Future<FeatureMapProjectRecord> _readProject(
    TrackedProjectEntity project,
  ) async {
    final packages = await pubspecDatasource.readPackages(project.path);
    final root = await pubspecDatasource.readRoot(project.path);

    return FeatureMapProjectRecord(
      project: project,
      hasApp: await pubspecDatasource.hasApp(project.path),
      packages: packages,
      pathDependencies: [
        ...?root?.pathDependencies,
        for (final package in packages) ...package.pathDependencies,
      ],
    );
  }
}
