import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/chat_settings_entity.dart';
import '../../domain/dto/enums/chat_permission_mode_enum.dart';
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

    if (!file.existsSync()) {
      return [];
    }

    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final projects = json['projects'] as List<dynamic>? ?? [];

    return [
      for (final project in projects.whereType<Map<String, dynamic>>())
        TrackedProjectModel.fromJson(project),
    ];
  }

  Future<void> saveProjects(List<TrackedProjectEntity> projects) async {
    final file = _projectsFile;
    file.parent.createSync(recursive: true);

    final json = {
      'projects': [
        for (final project in projects)
          TrackedProjectModel.fromEntity(project).toJson(),
      ],
    };

    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
  }

  Future<List<HarnessPrincipleEntity>> getPrinciples() async {
    return [
      for (final directory in _subdirectories('principles'))
        ?_readPrinciple(directory),
    ];
  }

  Future<HarnessPrincipleEntity?> getPrinciple(String id) async {
    return _readPrinciple(
      Directory(p.join(trackerDirectory, 'principles', id)),
    );
  }

  File get _settingsFile => File(p.join(trackerDirectory, 'settings.json'));

  Future<RunSettingsEntity> getSettings() async {
    final json = _readJson(_settingsFile.path);
    final device = json?['runDevice'];

    return device is String && device.isNotEmpty
        ? RunSettingsEntity(defaultDevice: device)
        : const RunSettingsEntity();
  }

  Future<void> saveSettings(RunSettingsEntity settings) async {
    _updateSettings({'runDevice': settings.defaultDevice});
  }

  Future<ChatSettingsEntity> getChatSettings() async {
    final json = _readJson(_settingsFile.path);

    return ChatSettingsEntity(
      permissionMode: json?['chatPermissionMode'] == 'auto'
          ? ChatPermissionModeEnum.auto
          : ChatPermissionModeEnum.ask,
    );
  }

  Future<void> saveChatSettings(ChatSettingsEntity settings) async {
    _updateSettings({'chatPermissionMode': settings.permissionMode.name});
  }

  void _updateSettings(Map<String, dynamic> values) {
    _writeJson(_settingsFile.path, {
      ...?_readJson(_settingsFile.path),
      ...values,
    });
  }

  Future<List<HarnessSetupEntity>> getSetups() async {
    return [
      for (final directory in _subdirectories('setups'))
        if (_readJson(p.join(directory.path, 'setup.json')) case final json?)
          HarnessSetupModel.fromJson(
            json,
            fallbackId: p.basename(directory.path),
          ),
    ];
  }

  Future<void> saveSetup(HarnessSetupEntity setup) async {
    _writeJson(
      p.join(trackerDirectory, 'setups', setup.id, 'setup.json'),
      HarnessSetupModel.fromEntity(setup).toJson(),
    );
  }

  Future<List<ProjectGroupEntity>> getGroups() async {
    return [
      for (final directory in _subdirectories('groups'))
        if (_readJson(p.join(directory.path, 'group.json')) case final json?)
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
    _writeJson(
      p.join(group.directory, 'group.json'),
      ProjectGroupModel.fromEntity(group).toJson(),
    );

    final claudeMdFile = File(group.claudeMdPath);

    if (!claudeMdFile.existsSync()) {
      claudeMdFile.writeAsStringSync(claudeMd);
    }
  }

  Future<List<HarnessProposalEntity>> getProposals() async {
    return [
      for (final directory in _subdirectories('proposals'))
        ?_readProposal(directory),
    ];
  }

  Future<HarnessProposalEntity?> getProposal(String id) async {
    return _readProposal(Directory(p.join(trackerDirectory, 'proposals', id)));
  }

  Future<String?> readTextFile(String path) async {
    var expanded = path.trim();

    if (expanded == '~' || expanded.startsWith('~/')) {
      expanded = (Platform.environment['HOME'] ?? '') + expanded.substring(1);
    }

    final file = File(expanded);

    return file.existsSync() ? file.readAsStringSync() : null;
  }

  Future<void> saveNewProposal({
    required String id,
    required String title,
    required String document,
    ProposalStatusEnum status = ProposalStatusEnum.open,
  }) async {
    final directory = p.join(trackerDirectory, 'proposals', id);

    File(p.join(directory, 'proposal.md'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(document);
    _writeJson(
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
    File(p.join(trackerDirectory, 'proposals', id, 'proposal.md'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(document);
  }

  Future<void> updateProposalJson(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final path = p.join(trackerDirectory, 'proposals', id, 'proposal.json');

    _writeJson(path, {...?_readJson(path), ...fields});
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

    if (!directory.existsSync()) {
      return [];
    }

    return [
      for (final file in directory.listSync().whereType<File>())
        if (file.path.endsWith('.json'))
          ProposalFixModel.fromJson(
            _readJson(file.path) ?? const {},
            fallbackProject: p.basenameWithoutExtension(file.path),
          ),
    ];
  }

  Future<void> saveFixRequest({
    required String proposalId,
    required String project,
    required FixModeEnum mode,
  }) async {
    _writeJson(
      fixFilePath(proposalId, project),
      ProposalFixModel.requestJson(
        project: project,
        mode: mode,
        requestedAt: DateTime.now(),
      ),
    );
  }

  Future<void> savePrinciple(HarnessPrincipleEntity principle) async {
    _writeJson(
      p.join(trackerDirectory, 'principles', principle.id, 'principle.json'),
      HarnessPrincipleModel.toJson(principle),
    );
  }

  Future<List<PrincipleGroupEntity>> getPrincipleGroups() async {
    final json = _readJson(_principleGroupsPath);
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
    _writeJson(_principleGroupsPath, {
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
    final json = _readJson(principleSuggestionPath(id));

    return json == null ? null : PrincipleSuggestionModel.fromJson(json);
  }

  Future<void> deletePrincipleSuggestion(String id) async {
    final file = File(principleSuggestionPath(id));

    if (file.existsSync()) {
      file.deleteSync();
    }
  }

  Future<void> deletePrinciple(String id) async {
    final directory = Directory(p.join(trackerDirectory, 'principles', id));

    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  }

  String get syncProcedurePath => p.normalize(
    p.absolute(p.join(trackerDirectory, 'syncs', 'PROCEDURE.md')),
  );

  Future<List<SyncRunEntity>> getSyncs() async {
    return [
      for (final directory in _subdirectories('syncs'))
        if (_readJson(p.join(directory.path, 'sync.json')) case final json?)
          SyncRunModel.fromJson(json, fallbackId: p.basename(directory.path)),
    ];
  }

  Future<SyncRunEntity?> getSync(String id) async {
    final json = _readJson(p.join(trackerDirectory, 'syncs', id, 'sync.json'));

    return json == null ? null : SyncRunModel.fromJson(json, fallbackId: id);
  }

  Future<void> saveSync(SyncRunEntity sync) async {
    _writeJson(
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

    if (!directory.existsSync()) {
      return [];
    }

    return [
      for (final file in directory.listSync().whereType<File>())
        if (file.path.endsWith('.json'))
          SyncReportModel.fromJson(
            _readJson(file.path) ?? const {},
            fallbackProject: p.basenameWithoutExtension(file.path),
          ),
    ];
  }

  Future<void> saveSyncReportRequest({
    required String syncId,
    required String project,
    required SyncModeEnum mode,
  }) async {
    _writeJson(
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

    _writeJson(path, {...?_readJson(path), ...fields});
  }

  Future<String> fingerprint() async {
    final directory = Directory(trackerDirectory);

    if (!directory.existsSync()) {
      return '';
    }

    final entries = <String>[];

    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File) {
        continue;
      }

      final stat = entity.statSync();
      entries.add('${entity.path}:${stat.size}:${stat.modified}');
    }

    entries.sort();

    return entries.join('\n');
  }

  List<Directory> _subdirectories(String name) {
    final directory = Directory(p.join(trackerDirectory, name));

    if (!directory.existsSync()) {
      return [];
    }

    return directory.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
  }

  Map<String, dynamic>? _readJson(String path) {
    final file = File(path);

    if (!file.existsSync()) {
      return null;
    }

    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  void _writeJson(String path, Map<String, dynamic> json) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
  }

  HarnessProposalEntity? _readProposal(Directory directory) {
    final document = File(p.join(directory.path, 'proposal.md'));

    if (!document.existsSync()) {
      return null;
    }

    return HarnessProposalModel.fromJson(
      _readJson(p.join(directory.path, 'proposal.json')) ?? const {},
      fallbackId: p.basename(directory.path),
      documentPath: p.normalize(p.absolute(document.path)),
      document: document.readAsStringSync(),
    );
  }

  HarnessPrincipleEntity? _readPrinciple(Directory directory) {
    final json = _readJson(p.join(directory.path, 'principle.json'));

    if (json == null) {
      return null;
    }

    return HarnessPrincipleModel.fromJson(
      json,
      fallbackId: p.basename(directory.path),
    );
  }
}
