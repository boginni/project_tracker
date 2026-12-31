import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/firestore_datasource.dart';

class _MockSession extends Mock implements AuthSessionRepository {}

class _StatusAdapter implements HttpClientAdapter {
  const _StatusAdapter(this.statusCode);

  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{}',
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  FirestoreDatasource datasourceAnswering(int statusCode) {
    final session = _MockSession();
    when(
      session.accessToken,
    ).thenAnswer((_) async => const Result.success('token'));

    return FirestoreDatasource(
      Dio()..httpClientAdapter = _StatusAdapter(statusCode),
      session,
      projectId: 'p',
    );
  }

  test(
    'given rules that refuse access when reading or writing then it fails with permission denied',
    () async {
      final datasource = datasourceAnswering(403);

      await expectLater(
        datasource.listDocuments('users/u/groups'),
        throwsA(isA<AccountPermissionDeniedFailure>()),
      );
      await expectLater(
        datasource.setDocument('users/u/groups/music', const {}),
        throwsA(isA<AccountPermissionDeniedFailure>()),
      );
    },
  );

  test(
    'given another server error when reading then it is not taken for a permission problem',
    () async {
      await expectLater(
        datasourceAnswering(500).listDocuments('users/u/groups'),
        throwsA(isA<DioException>()),
      );
    },
  );
}
