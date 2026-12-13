import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_mode_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/fix_status_enum.dart';
import 'package:project_tracker/src/domain/dto/enums/proposal_status_enum.dart';
import 'package:project_tracker/src/domain/dto/params/add_proposal_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/request_fixes_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/save_proposal_document_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/write_proposal_params_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/external/datasources/proposal_detail_datasource.dart';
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
    repository = ProposalRepositoryImpl(
      TrackerDatasource(tracker),
      ProposalDetailDatasource(
        TrackerDatasource(tracker),
        const _InlineIsolateDatasource(),
      ),
    );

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

  test(
    'given a title when writing a proposal then a numbered draft starts with that heading',
    () async {
      File(p.join(tracker, 'proposals/0002-old/proposal.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('# Old\n');

      final result = await repository.writeProposal(
        const WriteProposalParamsEntity(title: ' Store states are screens '),
      );

      final proposal = result.success;
      expect(proposal.id, '0003-store-states-are-screens');
      expect(proposal.status, ProposalStatusEnum.draft);
      expect(proposal.title, 'Store states are screens');
      expect(proposal.document, startsWith('# Store states are screens\n'));
    },
  );

  test(
    'given a draft when saving its document then the title follows the heading and the status stays',
    () async {
      final draft = (await repository.writeProposal(
        const WriteProposalParamsEntity(title: 'First'),
      )).success;

      final result = await repository.saveDocument(
        SaveProposalDocumentParamsEntity(
          id: draft.id,
          document: '# Second\n\nBody',
        ),
      );

      expect(result.success.title, 'Second');
      expect(result.success.document, '# Second\n\nBody');
      expect(result.success.status, ProposalStatusEnum.draft);
    },
  );

  test('given a draft when marking it ready then it is open', () async {
    final draft = (await repository.writeProposal(
      const WriteProposalParamsEntity(title: 'First'),
    )).success;

    final result = await repository.markReady(draft.id);

    expect(result.success.status, ProposalStatusEnum.open);
    expect(result.success.createdAt, isNotNull);
  });

  test(
    'given an unknown id when saving a document then nothing is written',
    () async {
      final result = await repository.saveDocument(
        const SaveProposalDocumentParamsEntity(id: '0009-ghost', document: 'x'),
      );

      expect(result.failure, isA<ProposalNotFoundFailure>());
      expect(
        Directory(p.join(tracker, 'proposals/0009-ghost')).existsSync(),
        isFalse,
      );
    },
  );
}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}
