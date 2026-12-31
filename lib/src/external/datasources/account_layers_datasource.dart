import '../../domain/dto/entities/account_project_entity.dart';
import '../dto/models/account_group_model.dart';
import '../dto/models/account_setup_model.dart';
import '../dto/models/records/account_layers_record.dart';
import 'firestore_datasource.dart';
import 'tracker_datasource.dart';

class AccountLayersDatasource {
  const AccountLayersDatasource(
    this.firestoreDatasource,
    this.trackerDatasource, {
    required this.projectsDirectory,
  });

  final FirestoreDatasource firestoreDatasource;
  final TrackerDatasource trackerDatasource;
  final String projectsDirectory;

  /// Recreates the groups and setups [projects] need from the account.
  ///
  /// Returns every group and setup in the tracker afterwards.
  Future<AccountLayersRecord> restoreLayers(
    List<AccountProjectEntity> projects,
  ) async {
    final userId = await firestoreDatasource.currentUserId();
    final setupIds = {
      for (final setup in await trackerDatasource.getSetups()) setup.id,
    };

    final groupIds = {
      for (final group in await trackerDatasource.getGroups()) group.id,
    };

    final neededGroupIds = {
      for (final project in projects) ?project.groupId,
    }.difference(groupIds);

    final savedGroups = neededGroupIds.isEmpty
        ? const <AccountGroupModel>[]
        : (await firestoreDatasource.listDocuments('users/$userId/groups'))
              .map(AccountGroupModel.fromFirestore)
              .where((group) => neededGroupIds.contains(group.id))
              .toList();
    final neededSetupIds = {
      for (final project in projects) ?project.setupId,
      for (final group in savedGroups) group.setupId,
    }.where((id) => id.isNotEmpty).toSet().difference(setupIds);

    final savedSetups = neededSetupIds.isEmpty
        ? const <AccountSetupModel>[]
        : (await firestoreDatasource.listDocuments('users/$userId/setups'))
              .map(AccountSetupModel.fromFirestore)
              .where((setup) => neededSetupIds.contains(setup.id));

    for (final setup in savedSetups) {
      await trackerDatasource.saveSetup(
        setup.toEntity(projectsDirectory: projectsDirectory),
      );
      setupIds.add(setup.id);
    }

    for (final group in savedGroups) {
      await trackerDatasource.saveGroup(
        group.toEntity(directory: trackerDatasource.groupDirectory(group.id)),
        claudeMd: group.claudeMd,
      );
      groupIds.add(group.id);
    }

    return AccountLayersRecord(setupIds: setupIds, groupIds: groupIds);
  }
}
