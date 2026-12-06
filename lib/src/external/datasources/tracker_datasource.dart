import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_rule_entity.dart';
import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/rule_report_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../dto/models/harness_rule_model.dart';
import '../dto/models/harness_setup_model.dart';
import '../dto/models/project_group_model.dart';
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
