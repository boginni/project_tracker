import '../../domain/dto/entities/alignment_detail_entity.dart';
import '../../domain/dto/entities/alignment_entry_entity.dart';
import '../../domain/dto/entities/alignment_run_entity.dart';
import '../../domain/dto/enums/alignment_result_status_enum.dart';
import 'agent_session_datasource.dart';
import 'alignment_datasource.dart';
import 'isolate_datasource.dart';
import 'tracker_datasource.dart';
import '../formats/alignment_brief_format.dart';

/// An alignment check with the results its agent wrote so far.
class AlignmentDetailDatasource {
  const AlignmentDetailDatasource(
    this.trackerDatasource,
    this.alignmentDatasource,
    this.sessionDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final AlignmentDatasource alignmentDatasource;
  final AgentSessionDatasource sessionDatasource;
  final IsolateDatasource isolateDatasource;

  Future<List<AlignmentDetailEntity>> getDetails() =>
      isolateDatasource.run(_readDetails);

  Future<AlignmentDetailEntity?> getDetail(String id) =>
      isolateDatasource.run(() => _readDetail(id));

  Future<List<AlignmentDetailEntity>> _readDetails() async => [
    for (final run in await alignmentDatasource.getAlignments())
      await compose(run, shouldCheckSession: true),
  ];

  Future<AlignmentDetailEntity?> _readDetail(String id) async {
    final run = await alignmentDatasource.getAlignment(id);

    return run == null ? null : compose(run, shouldCheckSession: true);
  }

  Future<AlignmentDetailEntity> compose(
    AlignmentRunEntity run, {
    bool shouldCheckSession = false,
  }) async {
    final principles = {
      for (final principle in await trackerDatasource.getPrinciples())
        principle.id: principle,
    };

    final results = await alignmentDatasource.getResults(run.id);
    final entries = [
      for (final id in run.principleIds)
        AlignmentEntryEntity(
          principleId: id,
          title: principles[id]?.title ?? id,
          resultFilePath: alignmentDatasource.resultFilePath(run.id, id),
          result: results[id],
        ),
    ];

    final isPending = entries.any(
      (entry) =>
          entry.result == null ||
          entry.result?.status == AlignmentResultStatusEnum.requested,
    );

    return AlignmentDetailEntity(
      run: run,
      entries: entries,
      agentStatus: shouldCheckSession && isPending
          ? await sessionDatasource.status(
              run.sessionId,
              startedAt: run.createdAt,
            )
          : null,
      procedurePath: alignmentDatasource.procedurePath,
      procedure: await alignmentDatasource.readProcedure() ?? '',
      agent: AlignmentBriefFormat(
        run: run,
        entries: entries,
        repositoryDirectory: trackerDatasource.repositoryDirectory,
        principlesDirectory: trackerDatasource.principlesDirectory,
        procedurePath: alignmentDatasource.procedurePath,
        runFilePath: alignmentDatasource.runFilePath(run.id),
        resultsDirectory: alignmentDatasource.resultsDirectory(run.id),
      ).brief(),
    );
  }
}
