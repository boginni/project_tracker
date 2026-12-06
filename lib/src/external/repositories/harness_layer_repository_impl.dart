import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/harness_tree_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/params/create_group_params_entity.dart';
import '../../domain/dto/params/create_setup_params_entity.dart';
import '../../domain/failures/tracker_failures.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../datasources/harness_datasource.dart';
import '../datasources/harness_history_datasource.dart';
import '../datasources/tracker_datasource.dart';
import 'harness_tree_builder.dart';

class HarnessLayerRepositoryImpl implements HarnessLayerRepository {
  final TrackerDatasource trackerDatasource;
  final HarnessDatasource harnessDatasource;
  final HarnessHistoryDatasource historyDatasource;

  const HarnessLayerRepositoryImpl(
    this.trackerDatasource,
    this.harnessDatasource,
    this.historyDatasource,
  );

  @override
  Future<Result<HarnessTreeEntity>> getTree() async {
    try {
      return Result.success(
        await HarnessTreeBuilder(
          trackerDatasource,
          harnessDatasource,
          historyDatasource,
        ).build(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<HarnessSetupEntity>> createSetup(
    CreateSetupParamsEntity params,
  ) async {
    try {
      final folder = harnessDatasource.resolveProjectFolder(
        params.templateDirectory,
      );

      if (folder == null) {
        return Result.failure(
          TemplateNotFoundFailure(params.templateDirectory, StackTrace.current),
        );
      }

      final id = harnessDatasource.projectName(folder);
      final setups = await trackerDatasource.getSetups();

      if (setups.any((setup) => setup.id == id)) {
        return Result.failure(
          LayerAlreadyExistsFailure(id, StackTrace.current),
        );
      }

      final setup = HarnessSetupEntity(
        id: id,
        name: id,
        templateDirectory: folder,
        createdAt: DateTime.now(),
      );

      await trackerDatasource.saveSetup(setup);

      return Result.success(setup);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProjectGroupEntity>> createGroup(
    CreateGroupParamsEntity params,
  ) async {
    try {
      final name = params.name.trim();
      final id = name
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');

      if (id.isEmpty) {
        return Result.failure(
          InvalidProjectNameFailure(name, StackTrace.current),
        );
      }

      final setups = await trackerDatasource.getSetups();

      if (!setups.any((setup) => setup.id == params.setupId)) {
        return Result.failure(
          SetupNotFoundFailure(params.setupId, StackTrace.current),
        );
      }

      final groups = await trackerDatasource.getGroups();

      if (groups.any((group) => group.id == id)) {
        return Result.failure(
          LayerAlreadyExistsFailure(id, StackTrace.current),
        );
      }

      final group = ProjectGroupEntity(
        id: id,
        name: name,
        setupId: params.setupId,
        directory: trackerDatasource.groupDirectory(id),
        createdAt: DateTime.now(),
      );

      await trackerDatasource.saveGroup(
        group,
        claudeMd:
            '# $name\n\n'
            'Harness layer shared by every project of the `$id` group, on top '
            'of the `${params.setupId}` setup. Add here only what this group '
            'needs beyond the setup.\n',
      );

      return Result.success(group);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
