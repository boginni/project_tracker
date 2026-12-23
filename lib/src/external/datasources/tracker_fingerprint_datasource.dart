import 'package:feature_agent/feature_agent.dart';
import 'dart:async';
import 'harness_datasource.dart';
import 'isolate_datasource.dart';
import 'tracker_datasource.dart';

class TrackerFingerprintDatasource {
  const TrackerFingerprintDatasource(
    this.trackerDatasource,
    this.harnessDatasource,
    this.runsRepository,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final AgentRunsRepository runsRepository;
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
      _runsFingerprint(),
    ]);

    return fingerprints.join('\n');
  }

  Future<String> _runsFingerprint() async {
    final fingerprintResult = await runsRepository.fingerprint();

    if (fingerprintResult.isFailure) {
      fingerprintResult.failure.throwError();
    }

    return fingerprintResult.success;
  }
}
