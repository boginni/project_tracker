import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/tracker_watch_repository.dart';
import '../datasources/tracker_fingerprint_datasource.dart';

class TrackerWatchRepositoryImpl implements TrackerWatchRepository {
  final TrackerFingerprintDatasource fingerprintDatasource;
  final Duration pollInterval;

  const TrackerWatchRepositoryImpl(
    this.fingerprintDatasource, {
    this.pollInterval = const Duration(seconds: 2),
  });

  @override
  Stream<Result<void>> watchChanges() {
    return Stream<void>.periodic(pollInterval)
        .asyncMap((_) => fingerprintDatasource.fingerprint())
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
}
