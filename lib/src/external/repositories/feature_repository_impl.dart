import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/feature_map_entity.dart';
import '../../domain/repositories/feature_repository.dart';
import '../datasources/background_runner.dart';
import '../datasources/pubspec_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'feature_map_builder.dart';

class FeatureRepositoryImpl implements FeatureRepository {
  final TrackerDatasource trackerDatasource;
  final PubspecDatasource pubspecDatasource;
  final BackgroundRunner backgroundRunner;

  const FeatureRepositoryImpl(
    this.trackerDatasource,
    this.pubspecDatasource,
    this.backgroundRunner,
  );

  @override
  Future<Result<FeatureMapEntity>> getFeatureMap() async {
    try {
      return Result.success(
        await _mapInBackground(
          backgroundRunner,
          trackerDatasource,
          pubspecDatasource,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<FeatureMapEntity> _mapInBackground(
    BackgroundRunner runner,
    TrackerDatasource tracker,
    PubspecDatasource pubspecs,
  ) => runner.run(() async {
    final projects = await tracker.getProjects();

    return FeatureMapBuilder(
      projects: [
        for (final project in projects)
          () {
            final packages = pubspecs.readPackages(project.path);

            return FeatureMapProjectInput(
              project: project,
              hasApp: pubspecs.hasApp(project.path),
              packages: packages,
              pathDependencies: [
                ...?pubspecs.readRoot(project.path)?.pathDependencies,
                for (final package in packages) ...package.pathDependencies,
              ],
            );
          }(),
      ],
    ).build();
  });
}
