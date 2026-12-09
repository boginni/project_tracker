import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/harness_principle_entity.dart';
import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/principle_alignment_summary_entity.dart';
import '../../domain/dto/entities/principle_catalog_entity.dart';
import '../../domain/dto/enums/alignment_result_status_enum.dart';
import '../../domain/dto/entities/principle_detail_entity.dart';
import '../../domain/dto/entities/principle_group_entity.dart';
import '../../domain/dto/entities/principle_writing_brief_entity.dart';
import '../../domain/dto/enums/principle_status_enum.dart';
import '../../domain/dto/params/create_principle_params_entity.dart';
import '../../domain/dto/params/save_principle_group_params_entity.dart';
import '../../domain/dto/params/save_principle_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/principle_repository.dart';
import '../datasources/alignment_datasource.dart';
import '../datasources/background_runner.dart';
import '../datasources/tracker_datasource.dart';
import 'principle_agent_planner.dart';

class PrincipleRepositoryImpl implements PrincipleRepository {
  final TrackerDatasource datasource;
  final AlignmentDatasource alignmentDatasource;
  final BackgroundRunner backgroundRunner;

  const PrincipleRepositoryImpl(
    this.datasource,
    this.alignmentDatasource,
    this.backgroundRunner,
  );

  @override
  Future<Result<PrincipleCatalogEntity>> getPrinciples() async {
    try {
      return Result.success(
        await _catalogInBackground(
          backgroundRunner,
          datasource,
          alignmentDatasource,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<PrincipleCatalogEntity> _catalogInBackground(
    BackgroundRunner runner,
    TrackerDatasource datasource,
    AlignmentDatasource alignments,
  ) => runner.run(
    () async => PrincipleCatalogEntity(
      groups: await datasource.getPrincipleGroups(),
      principles: await datasource.getPrinciples(),
      alignment: await _latestAlignment(alignments),
    ),
  );

  static Future<PrincipleAlignmentSummaryEntity?> _latestAlignment(
    AlignmentDatasource alignments,
  ) async {
    final run = (await alignments.getAlignments()).firstOrNull;

    if (run == null) {
      return null;
    }

    final results = await alignments.getResults(run.id);
    final verdicts = {
      for (final MapEntry(:key, :value) in results.entries)
        if (value.status == AlignmentResultStatusEnum.done) key: ?value.verdict,
    };

    return PrincipleAlignmentSummaryEntity(
      runId: run.id,
      createdAt: run.createdAt,
      verdicts: verdicts,
      checked: run.principleIds.length,
    );
  }

  @override
  Future<Result<PrincipleDetailEntity>> getPrinciple(String id) async {
    try {
      final detail = await _detailInBackground(
        backgroundRunner,
        datasource,
        id,
      );

      if (detail == null) {
        return Result.failure(
          PrincipleNotFoundFailure(id, StackTrace.current),
        );
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static Future<PrincipleDetailEntity?> _detailInBackground(
    BackgroundRunner runner,
    TrackerDatasource datasource,
    String id,
  ) => runner.run(() => _detail(datasource, id));

  static Future<PrincipleDetailEntity?> _detail(
    TrackerDatasource datasource,
    String id,
  ) async {
    final principle = await datasource.getPrinciple(id);

    if (principle == null) {
      return null;
    }

    return PrincipleDetailEntity(
      principle: principle,
      groups: await datasource.getPrincipleGroups(),
      suggestion: await datasource.getPrincipleSuggestion(id),
    );
  }

  @override
  Future<Result<PrincipleWritingBriefEntity>> planWritingImprovement(
    String id,
  ) async {
    try {
      final principle = await datasource.getPrinciple(id);

      if (principle == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      final setups = await datasource.getSetups()
        ..sort(_oldestFirst);
      final rulesPath = datasource.principleWritingRulesPath;

      return Result.success(
        PrincipleWritingBriefEntity(
          writingRulesPath: rulesPath,
          writingRules: await datasource.readTextFile(rulesPath) ?? '',
          agent:
              PrincipleAgentPlanner(
                repositoryDirectory: datasource.repositoryDirectory,
                principlesDirectory: datasource.principlesDirectory,
                writingRulesPath: rulesPath,
                mainClaudeMdPath: setups.firstOrNull?.claudeMdPath,
              ).improveWriting(
                principle: principle,
                principlePath: datasource.principleFilePath(id),
                suggestionPath: datasource.principleSuggestionPath(id),
              ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PrincipleDetailEntity>> applySuggestion(String id) async {
    try {
      final principle = await datasource.getPrinciple(id);
      final suggestion = await datasource.getPrincipleSuggestion(id);

      if (principle == null || suggestion == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      String pick(String suggested, String current) =>
          suggested.trim().isEmpty ? current : suggested.trim();

      await datasource.savePrinciple(
        HarnessPrincipleEntity(
          id: principle.id,
          title: pick(suggestion.title, principle.title),
          statement: pick(suggestion.statement, principle.statement),
          explanation: pick(suggestion.explanation, principle.explanation),
          implementation: pick(
            suggestion.implementation,
            principle.implementation,
          ),
          exceptions: suggestion.exceptions.trim(),
          status: principle.status,
          groupId: principle.groupId,
          importance: principle.importance,
          createdAt: principle.createdAt,
        ),
      );
      await datasource.deletePrincipleSuggestion(id);

      final detail = await _detail(datasource, id);

      if (detail == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PrincipleDetailEntity>> discardSuggestion(String id) async {
    try {
      await datasource.deletePrincipleSuggestion(id);
      final detail = await _detail(datasource, id);

      if (detail == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  static int _oldestFirst(HarnessSetupEntity a, HarnessSetupEntity b) {
    final byDate = (a.createdAt ?? DateTime(9999)).compareTo(
      b.createdAt ?? DateTime(9999),
    );

    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }

  @override
  Future<Result<HarnessPrincipleEntity>> createPrinciple(
    CreatePrincipleParamsEntity params,
  ) async {
    try {
      final title = params.title.trim();
      final existing = await datasource.getPrinciples();
      final number = existing
          .map((principle) => int.tryParse(principle.id.split('-').first) ?? 0)
          .fold(0, (highest, value) => value > highest ? value : highest);
      final principle = HarnessPrincipleEntity(
        id: '${(number + 1).toString().padLeft(4, '0')}-${_slug(title)}',
        title: title,
        statement: '',
        explanation: '',
        implementation: '',
        status: PrincipleStatusEnum.inactive,
        createdAt: DateTime.now(),
      );

      await datasource.savePrinciple(principle);

      return Result.success(principle);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PrincipleDetailEntity>> savePrinciple(
    SavePrincipleParamsEntity params,
  ) async {
    try {
      final current = await datasource.getPrinciple(params.id);

      if (current == null) {
        return Result.failure(
          PrincipleNotFoundFailure(params.id, StackTrace.current),
        );
      }

      final principle = HarnessPrincipleEntity(
        id: current.id,
        title: params.title.trim().isEmpty
            ? current.title
            : params.title.trim(),
        statement: params.statement.trim(),
        explanation: params.explanation.trim(),
        implementation: params.implementation.trim(),
        exceptions: params.exceptions.trim(),
        status: params.status,
        createdAt: current.createdAt,
        groupId: params.groupId,
        importance: params.importance.clamp(0, 100),
      );

      await datasource.savePrinciple(principle);

      return Result.success(
        PrincipleDetailEntity(
          principle: principle,
          groups: await datasource.getPrincipleGroups(),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> deletePrinciple(String id) async {
    try {
      if (await datasource.getPrinciple(id) == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      await datasource.deletePrinciple(id);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PrincipleGroupEntity>> savePrincipleGroup(
    SavePrincipleGroupParamsEntity params,
  ) async {
    try {
      final groups = await datasource.getPrincipleGroups();
      final title = params.title.trim();
      final existingId = params.id;
      final id = existingId ?? _uniqueGroupId(title, groups);
      final group = PrincipleGroupEntity(
        id: id,
        title: title.isEmpty ? id : title,
        description: params.description.trim(),
      );
      final isNew = !groups.any((other) => other.id == id);

      await datasource.savePrincipleGroups([
        for (final other in groups) other.id == id ? group : other,
        if (isNew) group,
      ]);

      return Result.success(group);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> deletePrincipleGroup(String id) async {
    try {
      final groups = await datasource.getPrincipleGroups();

      await datasource.savePrincipleGroups([
        for (final group in groups)
          if (group.id != id) group,
      ]);

      for (final principle in await datasource.getPrinciples()) {
        if (principle.groupId == id) {
          await datasource.savePrinciple(
            HarnessPrincipleEntity(
              id: principle.id,
              title: principle.title,
              statement: principle.statement,
              explanation: principle.explanation,
              implementation: principle.implementation,
              exceptions: principle.exceptions,
              status: principle.status,
              createdAt: principle.createdAt,
              importance: principle.importance,
            ),
          );
        }
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  String _uniqueGroupId(String title, List<PrincipleGroupEntity> groups) {
    final base = _slug(title);
    final taken = {for (final group in groups) group.id};
    var id = base;
    var suffix = 2;

    while (taken.contains(id)) {
      id = '$base-${suffix++}';
    }

    return id;
  }

  String _slug(String title) {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final short = slug.length > 48
        ? slug.substring(0, 48).replaceAll(RegExp(r'-+$'), '')
        : slug;

    return short.isEmpty ? 'principle' : short;
  }
}
