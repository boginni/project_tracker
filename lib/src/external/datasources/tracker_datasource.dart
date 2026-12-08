import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_proposal_entity.dart';
import '../../domain/dto/enums/fix_mode_enum.dart';
import '../../domain/dto/entities/harness_rule_entity.dart';
import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/proposal_fix_entity.dart';
import '../../domain/dto/entities/rule_report_entity.dart';
import '../../domain/dto/entities/run_settings_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../dto/models/harness_proposal_model.dart';
import '../dto/models/harness_rule_model.dart';
import '../dto/models/harness_setup_model.dart';
import '../dto/models/project_group_model.dart';
import '../dto/models/proposal_fix_model.dart';
import '../dto/models/rule_report_model.dart';
import '../dto/models/tracked_project_model.dart';

class TrackerDatasource {
  final String trackerDirectory;

  const TrackerDatasource(this.trackerDirectory);

  File get _projectsFile => File(p.join(trackerDirectory, 'projects.json'));

  Directory get _rulesDirectory => Directory(
    p.join(trackerDirectory, 'rules'),
  );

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

  Future<List<HarnessRuleEntity>> getRules() async {
    final directory = _rulesDirectory;

    if (!directory.existsSync()) {
      return [];
    }

    final ruleDirectories = directory.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final ruleDirectory in ruleDirectories) ?_readRule(ruleDirectory),
    ];
  }

  Future<HarnessRuleEntity?> getRule(String id) async {
    return _readRule(Directory(p.join(_rulesDirectory.path, id)));
  }

  Future<List<RuleReportEntity>> getReports(String ruleId) async {
    final directory = Directory(
      p.join(_rulesDirectory.path, ruleId, 'reports'),
    );

    if (!directory.existsSync()) {
      return [];
    }

    final files =
        directory
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    return [
      for (final file in files)
        RuleReportModel.fromJson(
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
          ruleId: ruleId,
          fallbackProjectName: p.basenameWithoutExtension(file.path),
        ),
    ];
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
    final file = _settingsFile;
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'runDevice': settings.defaultDevice})}\n',
    );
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
      ),
    );
  }

  String reportFilePath(String ruleId, String target) {
    return p.normalize(
      p.absolute(
        p.join(_rulesDirectory.path, ruleId, 'reports', '$target.json'),
      ),
    );
  }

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

  HarnessRuleEntity? _readRule(Directory directory) {
    final file = File(p.join(directory.path, 'rule.json'));

    if (!file.existsSync()) {
      return null;
    }

    return HarnessRuleModel.fromJson(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
      fallbackId: p.basename(directory.path),
    );
  }
}
