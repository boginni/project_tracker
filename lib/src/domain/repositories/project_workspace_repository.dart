import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/project_task_entity.dart';
import '../dto/entities/project_workspace_entity.dart';
import '../dto/enums/task_status_enum.dart';
import '../dto/params/add_reminder_params_entity.dart';
import '../dto/params/add_task_params_entity.dart';

abstract interface class ProjectWorkspaceRepository {
  Stream<Result<ProjectWorkspaceEntity>> watchWorkspace(String projectName);

  Future<Result<ProjectWorkspaceEntity>> getWorkspace(String projectName);

  Future<Result<void>> saveGoals(String projectName, String goals);

  Future<Result<void>> addReminder(AddReminderParamsEntity params);

  Future<Result<void>> setReminderDone(
    String projectName,
    String reminderId, {
    required bool isDone,
  });

  Future<Result<void>> deleteReminder(String projectName, String reminderId);

  Future<Result<ProjectTaskEntity>> addTask(AddTaskParamsEntity params);

  Future<Result<ProjectTaskEntity>> startTask(
    String projectName,
    String taskId,
  );

  Future<Result<void>> setTaskStatus(
    String projectName,
    String taskId,
    TaskStatusEnum status,
  );

  Future<Result<void>> deleteTask(String projectName, String taskId);
}
