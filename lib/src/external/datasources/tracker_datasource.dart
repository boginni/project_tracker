import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/principle_suggestion_entity.dart';
import '../../domain/dto/entities/harness_proposal_entity.dart';
import '../../domain/dto/enums/fix_mode_enum.dart';
import '../../domain/dto/enums/proposal_status_enum.dart';
import '../../domain/dto/enums/sync_mode_enum.dart';
import '../../domain/dto/entities/harness_principle_entity.dart';
import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/proposal_fix_entity.dart';
import '../../domain/dto/entities/run_settings_entity.dart';
import '../../domain/dto/entities/sync_report_entity.dart';
import '../../domain/dto/entities/sync_run_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../dto/models/principle_suggestion_model.dart';
import '../dto/models/harness_proposal_model.dart';
import '../dto/models/harness_principle_model.dart';
import '../dto/models/principle_group_model.dart';
import '../../domain/dto/entities/principle_group_entity.dart';
import '../dto/models/harness_setup_model.dart';
import '../dto/models/project_group_model.dart';
import '../dto/models/proposal_fix_model.dart';
import '../dto/models/sync_report_model.dart';
import '../dto/models/sync_run_model.dart';
import '../dto/models/tracked_project_model.dart';

class TrackerDatasource {
  final String trackerDirectory;

  const TrackerDatasource(this.trackerDirectory);

  File get _projectsFile => File(p.join(trackerDirectory, 'projects.json'));

  Future<List<TrackedProjectEntity>> getProjects() async {
    final file = _projectsFile;

    if (await file.exists() == false) {
      return [];
    }

    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final projects = json['projects'] as List<dynamic>? ?? [];

    return [
      for (final project in projects.whereType<Map<String, dynamic>>())
        TrackedProjectModel.fromJson(project),
    ];
  }

  Future<TrackedProjectEntity?> getProject(String name) async =>
      (await getProjects())
          .where((project) => project.name == name)
          .firstOrNull;

  Future<void> saveProjects(List<TrackedProjectEntity> projects) async {
    final file = _projectsFile;

    await file.parent.create(recursive: true);

    final json = {
      'projects': [
        for (final project in projects)
          TrackedProjectModel.fromEntity(project).toJson(),
      ],
    };

    await file.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
  }

  Future<List<HarnessPrincipleEntity>> getPrinciples() async {
    return [
      for (final directory in await _listDirectories('principles'))
        ?await _readPrinciple(directory),
    ];
  }

  Future<HarnessPrincipleEntity?> getPrinciple(String id) async {
    return _readPrinciple(
      Directory(p.join(trackerDirectory, 'principles', id)),
    );
  }

  File get _settingsFile => File(p.join(trackerDirectory, 'settings.json'));

  Future<RunSettingsEntity> getSettings() async {
    final json = await _readJson(_settingsFile.path);
    final device = json?['runDevice'];

    return device is String && device.isNotEmpty
        ? RunSettingsEntity(defaultDevice: device)
        : const RunSettingsEntity();
  }

  Future<void> saveSettings(RunSettingsEntity settings) async {
    await _updateSettings({'runDevice': settings.defaultDevice});
  }

  Future<Map<String, Object>> getAppSettings() async {
    final savedSettings = await _readJson(_settingsFile.path) ?? const {};

    return {
      for (final setting in savedSettings.entries) setting.key: ?setting.value,
    };
  }

  Future<void> saveAppSettings(Map<String, Object?> changes) =>
      _updateSettings(changes);

  File get _agentSessionsFile =>
      File(p.join(trackerDirectory, 'agent_sessions.json'));

  Future<Set<String>> getAgentSessionIds() async => {
    for (final session in await _agentSessions())
      if (session['id'] case final String id) id,
  };

  Future<void> addAgentSession({
    required String id,
    required String name,
    required DateTime startedAt,
  }) async {
    await _writeJson(_agentSessionsFile.path, {
      'sessions': [
        ...await _agentSessions(),
        {'id': id, 'name': name, 'startedAt': startedAt.toIso8601String()},
      ],
    });
  }

  Future<List<Map<String, dynamic>>> _agentSessions() async {
    final json = await _readJson(_agentSessionsFile.path);
    final sessions = json?['sessions'];

    return sessions is List
        ? sessions.whereType<Map<String, dynamic>>().toList()
        : const [];
  }

  Future<void> _updateSettings(Map<String, dynamic> values) async {
    final settings = {...?await _readJson(_settingsFile.path), ...values}
      ..removeWhere((key, value) => value == null);

    await _writeJson(_settingsFile.path, settings);
  }

  Future<List<HarnessSetupEntity>> getSetups() async {
    return [
      for (final directory in await _listDirectories('setups'))
        if (await _readJson(p.join(directory.path, 'setup.json'))
            case final json?)
          HarnessSetupModel.fromJson(
            json,
            fallbackId: p.basename(directory.path),
          ),
    ];
  }

  Future<void> saveSetup(HarnessSetupEntity setup) async {
    await _writeJson(
      p.join(trackerDirectory, 'setups', setup.id, 'setup.json'),
      HarnessSetupModel.fromEntity(setup).toJson(),
    );
  }

  Future<List<ProjectGroupEntity>> getGroups() async {
    return [
      for (final directory in await _listDirectories('groups'))
        if (await _readJson(p.join(directory.path, 'group.json'))
            case final json?)
          ProjectGroupModel.fromJson(
            json,
            directory: p.normalize(p.absolute(directory.path)),
            fallbackId: p.basename(directory.path),
          ),
    ];
  }

  String groupDirectory(String id) {
    return p.normalize(p.absolute(p.join(trackerDirectory, 'groups', id)));
  }

  Future<void> saveGroup(
    ProjectGroupEntity group, {
    required String claudeMd,
  }) async {
    await _writeJson(
      p.join(group.directory, 'group.json'),
      ProjectGroupModel.fromEntity(group).toJson(),
    );

    final claudeMdFile = File(group.claudeMdPath);

    if (await claudeMdFile.exists() == false) {
      await claudeMdFile.writeAsString(claudeMd);
    }
  }

  Future<List<HarnessProposalEntity>> getProposals() async {
    return [
      for (final directory in await _listDirectories('proposals'))
        ?await _readProposal(directory),
    ];
  }

  Future<HarnessProposalEntity?> getProposal(String id) async {
    return _readProposal(
      Directory(p.join(trackerDirectory, 'proposals', id)),
    );
  }

  Future<String?> readTextFile(String path) async {
    var expanded = path.trim();

    if (expanded == '~' || expanded.startsWith('~/')) {
      expanded = (Platform.environment['HOME'] ?? '') + expanded.substring(1);
    }

    final file = File(expanded);

    return (await file.exists()) ? (await file.readAsString()) : null;
  }

  Future<void> saveNewProposal({
    required String id,
    required String title,
    required String document,
    ProposalStatusEnum status = ProposalStatusEnum.open,
  }) async {
    final directory = p.join(trackerDirectory, 'proposals', id);

    final file = File(p.join(directory, 'proposal.md'));

    await file.parent.create(recursive: true);

    await file.writeAsString(document);
    await _writeJson(
      p.join(directory, 'proposal.json'),
      HarnessProposalModel.newJson(
        id: id,
        title: title,
        createdAt: DateTime.now(),
        status: status,
      ),
    );
  }

  Future<void> saveProposalDocument(String id, String document) async {
    final file = File(p.join(trackerDirectory, 'proposals', id, 'proposal.md'));

    await file.parent.create(recursive: true);
    await file.writeAsString(document);
  }

  Future<void> updateProposalJson(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final path = p.join(trackerDirectory, 'proposals', id, 'proposal.json');

    await _writeJson(path, {...?await _readJson(path), ...fields});
  }

  String get proposalTemplatePath => p.normalize(
    p.absolute(p.join(trackerDirectory, 'proposals', 'TEMPLATE.md')),
  );

  String fixFilePath(String proposalId, String project) {
    return p.normalize(
      p.absolute(
        p.join(
          trackerDirectory,
          'proposals',
          proposalId,
          'fixes',
          '$project.json',
        ),
      ),
    );
  }

  Future<List<ProposalFixEntity>> getFixes(String proposalId) async {
    final directory = Directory(
      p.join(trackerDirectory, 'proposals', proposalId, 'fixes'),
    );

    if (await directory.exists() == false) {
      return [];
    }

    return [
      for (final file in (await directory.list().toList()).whereType<File>())
        if (file.path.endsWith('.json'))
          ProposalFixModel.fromJson(
            await _readJson(file.path) ?? const {},
            fallbackProject: p.basenameWithoutExtension(file.path),
          ),
    ];
  }

  Future<void> saveFixRequest({
    required String proposalId,
    required String project,
    required FixModeEnum mode,
  }) async {
    await _writeJson(
      fixFilePath(proposalId, project),
      ProposalFixModel.requestJson(
        project: project,
        mode: mode,
        requestedAt: DateTime.now(),
      ),
    );
  }

  Future<void> savePrinciple(HarnessPrincipleEntity principle) async {
    await _writeJson(
      p.join(trackerDirectory, 'principles', principle.id, 'principle.json'),
      HarnessPrincipleModel.toJson(principle),
    );
  }

  Future<List<PrincipleGroupEntity>> getPrincipleGroups() async {
    final json = await _readJson(_principleGroupsPath);
    final groups = json?['groups'];

    return [
      if (groups is List<dynamic>)
        for (final group in groups.whereType<Map<String, dynamic>>())
          if (PrincipleGroupModel.fromJson(group) case final model
              when model.id.isNotEmpty)
            model,
    ];
  }

  Future<void> savePrincipleGroups(List<PrincipleGroupEntity> groups) async {
    await _writeJson(_principleGroupsPath, {
      'groups': [for (final group in groups) PrincipleGroupModel.toJson(group)],
    });
  }

  String get _principleGroupsPath =>
      p.join(trackerDirectory, 'principles', 'groups.json');

  String principleFilePath(String id) => p.normalize(
    p.absolute(p.join(trackerDirectory, 'principles', id, 'principle.json')),
  );

  String principleSuggestionPath(String id) => p.normalize(
    p.absolute(p.join(trackerDirectory, 'principles', id, 'suggestion.json')),
  );

  String get principlesDirectory =>
      p.normalize(p.absolute(p.join(trackerDirectory, 'principles')));

  String get principleWritingRulesPath =>
      p.join(principlesDirectory, 'WRITING.md');

  String get repositoryDirectory =>
      p.dirname(p.normalize(p.absolute(trackerDirectory)));

  Future<PrincipleSuggestionEntity?> getPrincipleSuggestion(String id) async {
    final json = await _readJson(principleSuggestionPath(id));

    return json == null ? null : PrincipleSuggestionModel.fromJson(json);
  }

  Future<void> deletePrincipleSuggestion(String id) async {
    final file = File(principleSuggestionPath(id));

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deletePrinciple(String id) async {
    final directory = Directory(p.join(trackerDirectory, 'principles', id));

    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  String get syncProcedurePath => p.normalize(
    p.absolute(p.join(trackerDirectory, 'syncs', 'PROCEDURE.md')),
  );

  Future<List<SyncRunEntity>> getSyncs() async {
    return [
      for (final directory in await _listDirectories('syncs'))
        if (await _readJson(p.join(directory.path, 'sync.json'))
            case final json?)
          SyncRunModel.fromJson(json, fallbackId: p.basename(directory.path)),
    ];
  }

  Future<SyncRunEntity?> getSync(String id) async {
    final json = await _readJson(
      p.join(trackerDirectory, 'syncs', id, 'sync.json'),
    );

    return json == null ? null : SyncRunModel.fromJson(json, fallbackId: id);
  }

  Future<void> saveSync(SyncRunEntity sync) async {
    await _writeJson(
      p.join(trackerDirectory, 'syncs', sync.id, 'sync.json'),
      SyncRunModel.toJson(sync),
    );
  }

  String syncReportFilePath(String syncId, String project) {
    return p.normalize(
      p.absolute(
        p.join(trackerDirectory, 'syncs', syncId, 'reports', '$project.json'),
      ),
    );
  }

  String syncClaudeMdSuggestionPath(String syncId, String project) {
    return p.normalize(
      p.absolute(
        p.join(trackerDirectory, 'syncs', syncId, 'claude_md', '$project.md'),
      ),
    );
  }

  Future<List<SyncReportEntity>> getSyncReports(String syncId) async {
    final directory = Directory(
      p.join(trackerDirectory, 'syncs', syncId, 'reports'),
    );

    if (await directory.exists() == false) {
      return [];
    }

    return [
      for (final file in (await directory.list().toList()).whereType<File>())
        if (file.path.endsWith('.json'))
          SyncReportModel.fromJson(
            await _readJson(file.path) ?? const {},
            fallbackProject: p.basenameWithoutExtension(file.path),
          ),
    ];
  }

  Future<void> saveSyncReportRequest({
    required String syncId,
    required String project,
    required SyncModeEnum mode,
  }) async {
    await _writeJson(
      syncReportFilePath(syncId, project),
      SyncReportModel.requestJson(
        project: project,
        mode: mode,
        requestedAt: DateTime.now(),
      ),
    );
  }

  Future<void> updateSyncReport(
    String syncId,
    String project,
    Map<String, dynamic> fields,
  ) async {
    final path = syncReportFilePath(syncId, project);

    await _writeJson(path, {...?await _readJson(path), ...fields});
  }

  Future<String> fingerprint() async {
    final directory = Directory(trackerDirectory);

    if (await directory.exists() == false) {
      return '';
    }

    final entries = <String>[];

    for (final entity in (await directory.list(recursive: true).toList())) {
      if (entity is! File) {
        continue;
      }

      final stat = await entity.stat();

      entries.add('${entity.path}:${stat.size}:${stat.modified}');
    }

    entries.sort();

    return entries.join('\n');
  }

  Future<List<Directory>> _listDirectories(String name) async {
    final directory = Directory(p.join(trackerDirectory, name));

    if (await directory.exists() == false) {
      return [];
    }

    return (await directory.list().toList()).whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
  }

  Future<Map<String, dynamic>?> _readJson(String path) async {
    final file = File(path);

    if (await file.exists() == false) {
      return null;
    }

    return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
  }

  Future<void> _writeJson(String path, Map<String, dynamic> json) async {
    final file = File(path);

    await file.parent.create(recursive: true);
    await file.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
  }

  Future<HarnessProposalEntity?> _readProposal(Directory directory) async {
    final document = File(p.join(directory.path, 'proposal.md'));

    if (await document.exists() == false) {
      return null;
    }

    return HarnessProposalModel.fromJson(
      await _readJson(p.join(directory.path, 'proposal.json')) ?? const {},
      fallbackId: p.basename(directory.path),
      documentPath: p.normalize(p.absolute(document.path)),
      document: await document.readAsString(),
    );
  }

  Future<HarnessPrincipleEntity?> _readPrinciple(Directory directory) async {
    final json = await _readJson(p.join(directory.path, 'principle.json'));

    if (json == null) {
      return null;
    }

    return HarnessPrincipleModel.fromJson(
      json,
      fallbackId: p.basename(directory.path),
    );
  }
}
