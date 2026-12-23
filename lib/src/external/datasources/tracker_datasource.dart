import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/dto/entities/harness_setup_entity.dart';
import '../../domain/dto/entities/project_group_entity.dart';
import '../../domain/dto/entities/run_settings_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import 'home_path_datasource.dart';
import '../dto/models/harness_setup_model.dart';
import '../dto/models/project_group_model.dart';
import '../dto/models/tracked_project_model.dart';

class TrackerDatasource {
  final String trackerDirectory;
  final HomePathDatasource homePath;

  const TrackerDatasource(
    this.trackerDirectory, {
    this.homePath = const HomePathDatasource(),
  });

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
        TrackedProjectModel.fromJson({
          ...project,
          'path': homePath.expand(project['path'] as String? ?? ''),
        }),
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
          {
            ...TrackedProjectModel.fromEntity(project).toJson(),
            'path': homePath.shorten(project.path),
          },
      ],
    };

    await file.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
  }

  File get _settingsFile => File(p.join(trackerDirectory, 'settings.json'));

  Future<RunSettingsEntity> getSettings() async {
    final json = await _readJson(_settingsFile.path);
    final device = json?['runDevice'];

    return device is String && device.isNotEmpty
        ? RunSettingsEntity(defaultDevice: device)
        : RunSettingsEntity(defaultDevice: Platform.operatingSystem);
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
            {
              ...json,
              'template': homePath.expand(json['template'] as String? ?? ''),
            },
            fallbackId: p.basename(directory.path),
          ),
    ];
  }

  Future<void> saveSetup(HarnessSetupEntity setup) async {
    await _writeJson(
      p.join(trackerDirectory, 'setups', setup.id, 'setup.json'),
      {
        ...HarnessSetupModel.fromEntity(setup).toJson(),
        'template': homePath.shorten(setup.templateDirectory),
      },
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

  Future<String> readGroupClaudeMd(ProjectGroupEntity group) async {
    final file = File(group.claudeMdPath);

    return await file.exists() ? file.readAsString() : '';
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

  String get proposalTemplatePath => p.normalize(
    p.absolute(p.join(trackerDirectory, 'proposals', 'TEMPLATE.md')),
  );

  String get principlesDirectory =>
      p.normalize(p.absolute(p.join(trackerDirectory, 'principles')));

  String get principleWritingRulesPath =>
      p.join(principlesDirectory, 'WRITING.md');

  String get repositoryDirectory =>
      p.dirname(p.normalize(p.absolute(trackerDirectory)));

  String get syncProcedurePath => p.normalize(
    p.absolute(p.join(trackerDirectory, 'syncs', 'PROCEDURE.md')),
  );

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
}
