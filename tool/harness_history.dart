import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/harness_history_repository_impl.dart';

import '../lib/src/external/datasources/harness_snapshot_datasource.dart';

const _usage = '''
Harness history: every harness file of every setup, group and project, versioned with git.

  dart run tool/harness_history.dart status                 pending (uncommitted) harness changes
  dart run tool/harness_history.dart commit "<message>"     snapshot and commit a version; prints its hash
  dart run tool/harness_history.dart head                   current version hash
  dart run tool/harness_history.dart mark-synced <project>...   set those projects' harnessVersion to the current version
''';

Future<void> main(List<String> args) async {
  final root = p.dirname(p.dirname(p.fromUri(Platform.script)));
  final tracker = TrackerDatasource(p.join(root, 'tracker'));
  final history = HarnessHistoryDatasource(p.join(root, 'harness_history'));
  final repository = HarnessHistoryRepositoryImpl(
    history,
    HarnessSnapshotDatasource(
      tracker,
      const HarnessDatasource(),
      history,
      const IsolateDatasource(),
    ),
  );

  switch (args) {
    case ['status']:
      final result = await repository.getHistory();

      if (result.isFailure) {
        _fail(result.failure);
      }

      final pending = result.success.pendingChanges;
      stdout.writeln(
        pending.isEmpty
            ? 'No pending harness changes.'
            : pending
                  .map(
                    (diff) =>
                        '${diff.kind.name.padRight(8)} ${diff.path} '
                        '(+${diff.addedLines} -${diff.removedLines})',
                  )
                  .join('\n'),
      );
    case ['commit', final message] when message.trim().isNotEmpty:
      final result = await repository.commit(message);

      if (result.isFailure) {
        _fail(result.failure);
      }

      final version = result.success;
      stdout.writeln(
        version == null
            ? 'Nothing to commit. Current version: ${await history.head()}'
            : '${version.hash} ${version.message}',
      );
    case ['head']:
      stdout.writeln(await history.head() ?? 'No versions yet.');
    case ['mark-synced', ...final names] when names.isNotEmpty:
      final head = await history.head();

      if (head == null) {
        _fail('No versions yet: commit one first.');
      }

      final projects = await tracker.getProjects();
      final unknown = names.where(
        (name) => !projects.any((project) => project.name == name),
      );

      if (unknown.isNotEmpty) {
        _fail('Unknown projects: ${unknown.join(', ')}');
      }

      await tracker.saveProjects([
        for (final project in projects)
          if (names.contains(project.name))
            TrackedProjectEntity(
              name: project.name,
              path: project.path,
              addedAt: project.addedAt,
              setupId: project.setupId,
              groupId: project.groupId,
              harnessVersion: head,
            )
          else
            project,
      ]);
      stdout.writeln('${names.join(', ')} → $head');
    default:
      stdout.write(_usage);
      exitCode = 64;
  }
}

Never _fail(Object error) {
  stderr.writeln(error);
  exit(1);
}
