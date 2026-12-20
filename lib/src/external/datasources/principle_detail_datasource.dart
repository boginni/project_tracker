import '../../domain/dto/entities/principle_alignment_summary_entity.dart';
import '../../domain/dto/entities/principle_catalog_entity.dart';
import '../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../domain/dto/entities/principle_detail_entity.dart';
import 'alignment_datasource.dart';
import 'isolate_datasource.dart';
import 'tracker_datasource.dart';

/// The principles with what was found and suggested about them.
class PrincipleDetailDatasource {
  const PrincipleDetailDatasource(
    this.trackerDatasource,
    this.alignmentDatasource,
    this.isolateDatasource,
  );

  final TrackerDatasource trackerDatasource;
  final AlignmentDatasource alignmentDatasource;
  final IsolateDatasource isolateDatasource;

  Future<PrincipleCatalogEntity> getCatalog() =>
      isolateDatasource.run(_readCatalog);

  Future<PrincipleCatalogEntity> _readCatalog() async => PrincipleCatalogEntity(
    groups: await trackerDatasource.getPrincipleGroups(),
    principles: await trackerDatasource.getPrinciples(),
    alignment: await _latestAlignment(),
  );

  Future<PrincipleAlignmentSummaryEntity?> _latestAlignment() async {
    final run = (await alignmentDatasource.getAlignments()).firstOrNull;

    if (run == null) {
      return null;
    }

    final results = await alignmentDatasource.getResults(run.id);
    final doneResults = results.entries.where(
      (result) => result.value.status == AlignmentResultStatusEnum.done,
    );
    final verdicts = {
      for (final result in doneResults) result.key: ?result.value.verdict,
    };

    return PrincipleAlignmentSummaryEntity(
      runId: run.id,
      createdAt: run.createdAt,
      verdicts: verdicts,
      checked: run.principleIds.length,
    );
  }

  Future<PrincipleDetailEntity?> getDetail(String id) =>
      isolateDatasource.run(() => _readDetail(id));

  Future<PrincipleDetailEntity?> _readDetail(String id) async {
    final principle = await trackerDatasource.getPrinciple(id);

    if (principle == null) {
      return null;
    }

    return PrincipleDetailEntity(
      principle: principle,
      groups: await trackerDatasource.getPrincipleGroups(),
      suggestion: await trackerDatasource.getPrincipleSuggestion(id),
    );
  }
}
