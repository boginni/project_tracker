import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/enums/fix_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/proposal_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/add_proposal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/request_fixes_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/proposal_repository_impl.dart';

void main() {
  late Directory sandbox;
  late String tracker;
  late ProposalRepositoryImpl repository;

  void write(String relative, Object json) {
    File(p.join(tracker, relative))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(json));
  }

  setUp(() {
    sandbox = Directory.systemTemp.createTempSync('proposal_repository_test');
    tracker = p.join(sandbox.path, 'tracker');
    repository = ProposalRepositoryImpl(TrackerDatasource(tracker));

    write('projects.json', {
      'projects': [
        {'name': 'violin_app', 'path': '/p/violin_app', 'group': 'music'},
        {'name': 'gamerpg', 'path': '/p/gamerpg', 'setup': 'super'},
      ],
    });
    write('groups/music/group.json', {
      'id': 'music',
      'name': 'music',
      'setup': 'app_template',
    });
  });

  tearDown(() => sandbox.deleteSync(recursive: true));

  test(
    'given a markdown file when adding a proposal then it is numbered and stored open',
    () async {
      final source = File(p.join(sandbox.path, 'State and Widgets.md'))
        ..writeAsStringSync('# Change proposal: state\n\nbody\n');

      final first = await repository.addProposal(
        AddProposalParamsEntity(documentPath: source.path),
      );
      final second = await repository.addProposal(
        AddProposalParamsEntity(documentPath: source.path),
      );

      expect(first.success.id, '0001-state-and-widgets');
      expect(second.success.id, '0002-state-and-widgets');
      expect(first.success.title, 'Change proposal: state');
      expect(first.success.status, ProposalStatusEnum.open);
      expect(first.success.document, contains('body'));
    },
  );

  test(
    'given a missing file when adding a proposal then it fails without writing',
    () async {
      final result = await repository.addProposal(
        const AddProposalParamsEntity(documentPath: '/nope/missing.md'),
      );

      expect(result.failure, isA<ProposalDocumentNotFoundFailure>());
      expect((await repository.getProposals()).success, isEmpty);
    },
  );

  test(
    'given a setup-scoped proposal when requesting fixes then projects show scope and requested fixes',
    () async {
      write('proposals/0001-x/proposal.json', {
        'status': 'weird',
        'scope': {'kind': 'setup', 'id': 'app_template'},
      });
      File(
        p.join(tracker, 'proposals/0001-x/proposal.md'),
      ).writeAsStringSync('# X\n');

      final detail = (await repository.requestFixes(
        const RequestFixesParamsEntity(
          proposalId: '0001-x',
          modeByProject: {'violin_app': FixModeEnum.refactor},
        ),
      )).success;

      final violin = detail.projects.firstWhere(
        (entry) => entry.project.name == 'violin_app',
      );
      final gamerpg = detail.projects.firstWhere(
        (entry) => entry.project.name == 'gamerpg',
      );

      expect(detail.proposal.title, 'X');
      expect(detail.proposal.status, ProposalStatusEnum.open);
      expect(violin.isInScope, isTrue);
      expect(gamerpg.isInScope, isFalse);
      expect(violin.fix?.mode, FixModeEnum.refactor);
      expect(violin.fix?.status, FixStatusEnum.requested);
      expect(gamerpg.fix, isNull);
      expect(File(violin.fixFilePath).existsSync(), isTrue);
    },
  );

  test(
    'given an unknown project when requesting fixes then it fails',
    () async {
      File(p.join(tracker, 'proposals/0001-x/proposal.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# X\n');

      final result = await repository.requestFixes(
        const RequestFixesParamsEntity(
          proposalId: '0001-x',
          modeByProject: {'ghost': FixModeEnum.harness},
        ),
      );

      expect(result.failure, isA<ProjectNotFoundFailure>());
    },
  );
}
