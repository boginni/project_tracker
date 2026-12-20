import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/harness_principle_entity.dart';
import '../../domain/dto/entities/principle_catalog_entity.dart';
import '../../domain/dto/entities/principle_detail_entity.dart';
import '../../domain/dto/entities/principle_group_entity.dart';
import '../../domain/dto/entities/principle_writing_brief_entity.dart';
import '../../domain/dto/enums/principle_status_enum.dart';
import '../../domain/dto/params/create_principle_params_entity.dart';
import '../../domain/dto/params/save_principle_group_params_entity.dart';
import '../../domain/dto/params/save_principle_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/principle_repository.dart';
import '../datasources/principle_detail_datasource.dart';
import '../datasources/tracker_datasource.dart';
import '../formats/principle_brief_format.dart';
import '../formats/tracker_id_format.dart';

class PrincipleRepositoryImpl implements PrincipleRepository {
  final TrackerDatasource trackerDatasource;
  final PrincipleDetailDatasource principleDetailDatasource;

  const PrincipleRepositoryImpl(
    this.trackerDatasource,
    this.principleDetailDatasource,
  );

  @override
  Future<Result<PrincipleCatalogEntity>> getPrinciples() async {
    try {
      return Result.success(
        await principleDetailDatasource.getCatalog(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PrincipleDetailEntity>> getPrinciple(String id) async {
    try {
      final detail = await principleDetailDatasource.getDetail(id);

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

  @override
  Future<Result<PrincipleWritingBriefEntity>> planWritingImprovement(
    String id,
  ) async {
    try {
      final principle = await trackerDatasource.getPrinciple(id);

      if (principle == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      final setups = await trackerDatasource.getSetups()
        ..sort((setup, otherSetup) => setup.compareByAge(otherSetup));
      final rulesPath = trackerDatasource.principleWritingRulesPath;

      return Result.success(
        PrincipleWritingBriefEntity(
          writingRulesPath: rulesPath,
          writingRules: await trackerDatasource.readTextFile(rulesPath) ?? '',
          agent:
              PrincipleBriefFormat(
                repositoryDirectory: trackerDatasource.repositoryDirectory,
                principlesDirectory: trackerDatasource.principlesDirectory,
                writingRulesPath: rulesPath,
                mainClaudeMdPath: setups.firstOrNull?.claudeMdPath,
              ).improveWriting(
                principle: principle,
                principlePath: trackerDatasource.principleFilePath(id),
                suggestionPath: trackerDatasource.principleSuggestionPath(id),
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
      final principle = await trackerDatasource.getPrinciple(id);
      final suggestion = await trackerDatasource.getPrincipleSuggestion(id);

      if (principle == null || suggestion == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      String pick(String suggestedText, String currentText) =>
          suggestedText.trim().isEmpty ? currentText : suggestedText.trim();

      await trackerDatasource.savePrinciple(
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
      await trackerDatasource.deletePrincipleSuggestion(id);

      final detail = await principleDetailDatasource.getDetail(id);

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
      await trackerDatasource.deletePrincipleSuggestion(id);
      final detail = await principleDetailDatasource.getDetail(id);

      if (detail == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(detail);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessPrincipleEntity>> createPrinciple(
    CreatePrincipleParamsEntity params,
  ) async {
    try {
      final title = params.title.trim();
      final existing = await trackerDatasource.getPrinciples();
      final principle = HarnessPrincipleEntity(
        id: const TrackerIdFormat().next(
          [for (final principle in existing) principle.id],
          const TrackerIdFormat().slug(title, fallback: 'principle'),
        ),
        title: title,
        statement: '',
        explanation: '',
        implementation: '',
        status: PrincipleStatusEnum.inactive,
        createdAt: DateTime.now(),
      );

      await trackerDatasource.savePrinciple(principle);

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
      final currentPrinciple = await trackerDatasource.getPrinciple(params.id);

      if (currentPrinciple == null) {
        return Result.failure(
          PrincipleNotFoundFailure(params.id, StackTrace.current),
        );
      }

      final principle = HarnessPrincipleEntity(
        id: currentPrinciple.id,
        title: params.title.trim().isEmpty
            ? currentPrinciple.title
            : params.title.trim(),
        statement: params.statement.trim(),
        explanation: params.explanation.trim(),
        implementation: params.implementation.trim(),
        exceptions: params.exceptions.trim(),
        status: params.status,
        createdAt: currentPrinciple.createdAt,
        groupId: params.groupId,
        importance: params.importance.clamp(0, 100),
      );

      await trackerDatasource.savePrinciple(principle);

      return Result.success(
        PrincipleDetailEntity(
          principle: principle,
          groups: await trackerDatasource.getPrincipleGroups(),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> deletePrinciple(String id) async {
    try {
      if (await trackerDatasource.getPrinciple(id) == null) {
        return Result.failure(PrincipleNotFoundFailure(id, StackTrace.current));
      }

      await trackerDatasource.deletePrinciple(id);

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
      final groups = await trackerDatasource.getPrincipleGroups();
      final title = params.title.trim();
      final existingId = params.id;
      final id =
          existingId ??
          const TrackerIdFormat().unique(
            const TrackerIdFormat().slug(title, fallback: 'principle'),
            {for (final group in groups) group.id},
          );
      final group = PrincipleGroupEntity(
        id: id,
        title: title.isEmpty ? id : title,
        description: params.description.trim(),
      );
      final isNew = !groups.any((existingGroup) => existingGroup.id == id);

      await trackerDatasource.savePrincipleGroups([
        for (final existingGroup in groups)
          existingGroup.id == id ? group : existingGroup,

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
      final groups = await trackerDatasource.getPrincipleGroups();

      await trackerDatasource.savePrincipleGroups([
        for (final group in groups)
          if (group.id != id) group,
      ]);

      for (final principle in await trackerDatasource.getPrinciples()) {
        if (principle.groupId == id) {
          await trackerDatasource.savePrinciple(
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
}
