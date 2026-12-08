import 'dart:async';
import 'dart:isolate';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/tracker_watch_repository.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/tracker_datasource.dart';

class TrackerWatchRepositoryImpl implements TrackerWatchRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;

  const TrackerWatchRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
  );

  static const _pollInterval = Duration(seconds: 2);

  @override
  Stream<Result<void>> watchChanges() {
    return Stream.periodic(_pollInterval)
        .asyncMap((_) => _fingerprintInBackground(this))
        .distinct()
        .skip(1)
        .transform(
          StreamTransformer<String, Result<void>>.fromHandlers(
            handleData: (data, sink) => sink.add(const Result.success()),
            handleError: (error, stackTrace, sink) => sink.add(
              Result.failureFromCatch(error, stackTrace),
            ),
          ),
        );
  }

  static Future<String> _fingerprintInBackground(
    TrackerWatchRepositoryImpl repository,
  ) => Isolate.run(repository._fingerprint);

  Future<String> _fingerprint() async {
    final projects = await trackerDatasource.getProjects();

    final fingerprints = await Future.wait([
      trackerDatasource.fingerprint(),
      harnessDatasource.fingerprint([
        for (final project in projects) project.path,
      ]),
    ]);

    return fingerprints.join('\n');
  }
}
