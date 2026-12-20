import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/project_detail_entity.dart';
import '../dto/entities/project_identity_entity.dart';
import '../dto/entities/project_overview_entity.dart';
import '../dto/entities/tracked_project_entity.dart';
import '../dto/params/add_project_params_entity.dart';
import '../dto/params/create_project_params_entity.dart';
import '../dto/params/set_project_parent_params_entity.dart';

abstract interface class ProjectRepository {
  Future<Result<List<ProjectOverviewEntity>>> getProjectOverviews();

  Stream<Result<List<ProjectOverviewEntity>>> watchOverviews();

  Future<Result<ProjectDetailEntity>> getProjectDetail(String name);

  Future<Result<List<ProjectIdentityEntity>>> getProjectIdentities();

  Future<Result<TrackedProjectEntity>> addProject(
    AddProjectParamsEntity params,
  );

  Future<Result<TrackedProjectEntity>> createProject(
    CreateProjectParamsEntity params,
  );

  Future<Result<void>> setProjectParent(SetProjectParentParamsEntity params);

  Future<Result<void>> removeProject(String name);
}
