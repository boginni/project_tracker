import 'dart:async';
import 'agent_session_datasource.dart';
import 'harness_datasource.dart';
import 'isolate_datasource.dart';
import 'tracker_datasource.dart';

class TrackerFingerprintDatasource {
  const TrackerFingerprintDatasource(
    this.trackerDatasource,
    this.harnessDatasource,
    this.sessionDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final AgentSessionDatasource sessionDatasource;
  final IsolateDatasource isolateDatasource;

  /// Changes whenever something the app shows changes on disk.
  Future<String> fingerprint() => isolateDatasource.run(_readFingerprint);

  Future<String> _readFingerprint() async {
    final projects = await trackerDatasource.getProjects();

    final fingerprints = await Future.wait([
      trackerDatasource.fingerprint(),
      harnessDatasource.fingerprint([
        for (final project in projects) project.path,
      ]),
      sessionDatasource.fingerprint(),
    ]);

    return fingerprints.join('\n');
  }
}
