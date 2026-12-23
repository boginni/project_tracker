import '../dto/models/records/local_project_remote_record.dart';
import 'git_remote_datasource.dart';
import 'isolate_datasource.dart';
import 'tracker_datasource.dart';

class LocalProjectRemotesDatasource {
  const LocalProjectRemotesDatasource(
    this.trackerDatasource,
    this.remoteDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final GitRemoteDatasource remoteDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<LocalProjectRemoteRecord>> getProjects() =>
      isolateDatasource.run(_readProjects);

  Future<List<LocalProjectRemoteRecord>> _readProjects() async {
    final projects = await trackerDatasource.getProjects();

    return [
      for (final project in projects)
        LocalProjectRemoteRecord(
          project: project,
          remoteUrl: await remoteDatasource.remoteUrl(project.path),
          isCloned: await remoteDatasource.isCloned(project.path),
        ),
    ];
  }
}
