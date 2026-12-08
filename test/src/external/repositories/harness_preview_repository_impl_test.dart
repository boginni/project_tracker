import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_preview_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/harness_preview_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

class _MockHistoryDatasource extends Mock implements HarnessHistoryDatasource {}

void main() {
  late Directory root;
  late Directory project;
  late _MockTrackerDatasource tracker;
  late HarnessPreviewDatasource previews;
  late HarnessPreviewRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(<TrackedProjectEntity>[]));

  setUp(() async {
    root = Directory.systemTemp.createTempSync('preview_test');
    project = Directory('${root.path}/app')..createSync();
    File('${project.path}/CLAUDE.md').writeAsStringSync('old\n');
    tracker = _MockTrackerDatasource();
    previews = HarnessPreviewDatasource('${root.path}/tracker');
    final history = _MockHistoryDatasource();
    when(history.head).thenAnswer((_) async => 'abc123');
    when(tracker.getProjects).thenAnswer(
      (_) async => [TrackedProjectEntity(name: 'app', path: project.path)],
    );
    when(() => tracker.saveProjects(any())).thenAnswer((_) async {});
    repository = HarnessPreviewRepositoryImpl(tracker, previews, history);
    await previews.startPreview('app');
    File('${previews.filesDirectory('app')}/CLAUDE.md').writeAsStringSync(
      'new\n',
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  test(
    'given a preview still being written when applying then nothing changes',
    () async {
      final result = await repository.applyPreview('app');

      expect(result.failure, isA<PreviewNotReadyFailure>());
      expect(File('${project.path}/CLAUDE.md').readAsStringSync(), 'old\n');
    },
  );

  test(
    'given a finished preview when applying then its files land in the project, the project is marked synced and the preview goes away',
    () async {
      File(previews.statusFilePath('app')).writeAsStringSync(
        jsonEncode({'status': 'done', 'summary': 'ok'}),
      );

      final result = await repository.applyPreview('app');

      expect(result.isSuccess, isTrue);
      expect(File('${project.path}/CLAUDE.md').readAsStringSync(), 'new\n');
      final saved =
          verify(() => tracker.saveProjects(captureAny())).captured.single
              as List<TrackedProjectEntity>;
      expect(saved.single.harnessVersion, 'abc123');
      expect(Directory(previews.previewDirectory('app')).existsSync(), isFalse);
    },
  );
}
