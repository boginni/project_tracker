import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/failures/tracker_failures.dart';

/// The Firestore REST API, called as the signed-in [session] user.
///
/// QUIRK: FlutterFire's Firestore doesn't run on Linux, so the project's
/// security rules see this user through the ID token instead.
class FirestoreDatasource {
  const FirestoreDatasource(
    this.dio,
    this.session, {
    required this.projectId,
    this.emulatorHost = '',
    this.pageSize = 300,
  });

  final Dio dio;
  final AuthSessionRepository session;
  final String projectId;
  final String emulatorHost;
  final int pageSize;

  String get _documentsUrl {
    final host = emulatorHost.isEmpty
        ? 'https://firestore.googleapis.com'
        : 'http://$emulatorHost';

    return '$host/v1/projects/$projectId/databases/(default)/documents';
  }

  Future<String> currentUserId() async {
    _checkConfigured();

    final userResult = await session.currentUser();
    final user = userResult.isSuccess ? userResult.success : null;

    if (user == null) {
      throw const SignedOutFailure();
    }

    return user.id;
  }

  Future<List<Map<String, dynamic>>> listDocuments(
    String collectionPath,
  ) async {
    final documents = <Map<String, dynamic>>[];
    String? pageToken;

    do {
      final options = await _authorizedOptions();
      final queryParameters = {
        'pageSize': pageSize,
        'pageToken': ?pageToken,
      };
      final response = await _checkingPermission(
        () => dio.get<Map<String, dynamic>>(
          '$_documentsUrl/$collectionPath',
          queryParameters: queryParameters,
          options: options,
        ),
      );
      final page = response.data ?? const {};

      documents.addAll(
        (page['documents'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>(),
      );
      pageToken = page['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);

    return documents;
  }

  Future<void> setDocument(String path, Map<String, dynamic> fields) async {
    final options = await _authorizedOptions();

    await _checkingPermission(
      () => dio.patch<void>(
        '$_documentsUrl/$path',
        data: {'fields': fields},
        options: options,
      ),
    );
  }

  Future<T> _checkingPermission<T>(Future<T> Function() sendRequest) async {
    try {
      return await sendRequest();
    } on DioException catch (error, stackTrace) {
      if (error.response?.statusCode == 403) {
        throw AccountPermissionDeniedFailure(
          stackTrace,
          '${error.requestOptions.uri.path} ${error.response?.data}',
        );
      }

      rethrow;
    }
  }

  void _checkConfigured() {
    if (projectId.isEmpty) {
      throw const AccountNotConfiguredFailure();
    }
  }

  Future<Options> _authorizedOptions() async {
    _checkConfigured();

    final tokenResult = await session.accessToken();

    if (tokenResult.isFailure) {
      throw tokenResult.failure;
    }

    final token = tokenResult.success;

    if (token == null || token.isEmpty) {
      throw const SignedOutFailure();
    }

    return Options(headers: {'Authorization': 'Bearer $token'});
  }
}
