import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/harness_rule_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/rule_overview_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/rule_repository.dart';
import '../datasources/tracker_datasource.dart';

class RuleRepositoryImpl implements RuleRepository {
  final TrackerDatasource datasource;

  const RuleRepositoryImpl(this.datasource);

  @override
  Future<Result<List<RuleOverviewEntity>>> getRuleOverviews() async {
    try {
      final projects = await datasource.getProjects();
      final groups = await datasource.getGroups();
      final rules = await datasource.getRules();

      return Result.success([
        for (final rule in rules.reversed)
          await _toOverview(rule, projects, groups),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<RuleOverviewEntity>> getRuleOverview(String id) async {
    try {
      final rule = await datasource.getRule(id);

      if (rule == null) {
        return Result.failure(RuleNotFoundFailure(id, StackTrace.current));
      }

      return Result.success(
        await _toOverview(
          rule,
          await datasource.getProjects(),
          await datasource.getGroups(),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<RuleOverviewEntity> _toOverview(
    HarnessRuleEntity rule,
    List<TrackedProjectEntity> projects,
    List<ProjectGroupEntity> groups,
  ) async {
    final setupOfGroup = {for (final group in groups) group.id: group.setupId};
    final trackedNames = {for (final project in projects) project.name};
    final allReports = await datasource.getReports(rule.id);

    final reports = allReports
        .where((report) => trackedNames.contains(report.projectName))
        .toList();
    final reportedNames = {for (final report in reports) report.projectName};

    return RuleOverviewEntity(
      rule: rule,
      reports: reports,
      layerReports: allReports.where((report) => report.isLayerReport).toList(),
      pendingProjects: [
        for (final project in projects)
          if (!reportedNames.contains(project.name) &&
              rule.appliesTo(
                setupId: setupOfGroup[project.groupId] ?? project.setupId,
                groupId: project.groupId,
              ))
            project,
      ],
    );
  }
}
