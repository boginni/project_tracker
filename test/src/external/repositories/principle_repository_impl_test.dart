import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:project_tracker/src/domain/dto/enums/principle_status_enum.dart';
import 'package:project_tracker/src/domain/dto/entities/principle_group_entity.dart';
import 'package:project_tracker/src/domain/dto/params/create_principle_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/save_principle_group_params_entity.dart';
import 'package:project_tracker/src/domain/dto/params/save_principle_params_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_principle_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'dart:async';

import 'package:project_tracker/src/external/datasources/alignment_datasource.dart';
import 'package:project_tracker/src/external/datasources/isolate_datasource.dart';
import 'package:project_tracker/src/external/datasources/principle_detail_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/principle_repository_impl.dart';

class _MockTrackerDatasource extends Mock implements TrackerDatasource {}

class _InlineIsolateDatasource implements IsolateDatasource {
  const _InlineIsolateDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) async => work();
}

void main() {
  late _MockTrackerDatasource datasource;
  late PrincipleRepositoryImpl repository;

  setUp(() {
    datasource = _MockTrackerDatasource();
    repository = PrincipleRepositoryImpl(
      datasource,
      PrincipleDetailDatasource(
        datasource,
        const AlignmentDatasource('/nonexistent/tracker'),
        const _InlineIsolateDatasource(),
      ),
    );
  });

  test(
    'given groups and principles when listing then each group holds its principles, active first and most important first',
    () async {
      when(datasource.getPrincipleGroups).thenAnswer(
        (_) async => const [PrincipleGroupEntity(id: 'base', title: 'Base')],
      );
      when(datasource.getPrinciples).thenAnswer(
        (_) async => const [
          HarnessPrincipleEntity(
            id: '0001-a',
            title: 'a',
            statement: '',
            explanation: '',
            implementation: '',
            groupId: 'base',
            importance: 40,
          ),
          HarnessPrincipleEntity(
            id: '0002-b',
            title: 'b',
            statement: '',
            explanation: '',
            implementation: '',
            groupId: 'base',
            importance: 90,
          ),
          HarnessPrincipleEntity(
            id: '0003-c',
            title: 'c',
            statement: '',
            explanation: '',
            implementation: '',
            groupId: 'base',
            importance: 100,
            status: PrincipleStatusEnum.inactive,
          ),
          HarnessPrincipleEntity(
            id: '0004-d',
            title: 'd',
            statement: '',
            explanation: '',
            implementation: '',
            groupId: 'gone',
          ),
        ],
      );

      final catalog = (await repository.getPrinciples()).success;

      expect(catalog.principlesIn('base').map((principle) => principle.id), [
        '0002-b',
        '0001-a',
        '0003-c',
      ]);
      expect(catalog.principlesIn(null).map((principle) => principle.id), [
        '0004-d',
      ]);
    },
  );

  test(
    'given an unknown id when loading a principle then it fails with not found',
    () async {
      when(() => datasource.getPrinciple('x')).thenAnswer((_) async => null);

      final result = await repository.getPrinciple('x');

      expect(result.failure, isA<PrincipleNotFoundFailure>());
    },
  );

  test(
    'given a datasource error when listing then the failure is returned',
    () async {
      when(datasource.getPrinciples).thenThrow(const FormatException('bad'));

      final result = await repository.getPrinciples();

      expect(result.isFailure, isTrue);
    },
  );

  group('on files', () {
    late Directory root;
    late PrincipleRepositoryImpl repository;

    setUp(() {
      root = Directory.systemTemp.createTempSync('principle_files_test');
      repository = PrincipleRepositoryImpl(
        TrackerDatasource(root.path),
        PrincipleDetailDatasource(
          TrackerDatasource(root.path),
          AlignmentDatasource(root.path),
          const _InlineIsolateDatasource(),
        ),
      );
    });

    tearDown(() => root.deleteSync(recursive: true));

    test(
      'given a title when creating, saving and deleting a principle then the file follows',
      () async {
        final created = (await repository.createPrinciple(
          const CreatePrincipleParamsEntity(
            title: ' The store holds the state ',
          ),
        )).success;

        expect(created.id, '0001-the-store-holds-the-state');
        expect(created.status, PrincipleStatusEnum.inactive);

        final saved = (await repository.savePrinciple(
          SavePrincipleParamsEntity(
            id: created.id,
            title: 'The store holds the state',
            statement: ' say ',
            explanation: 'why',
            implementation: '> quote',
            status: PrincipleStatusEnum.active,
            groupId: null,
            importance: 120,
          ),
        )).success.principle;

        expect(saved.statement, 'say');
        expect(saved.createdAt, isNotNull);
        expect(saved.importance, 100);
        final reread = (await repository.getPrinciple(
          created.id,
        )).success.principle;
        expect(reread.status, PrincipleStatusEnum.active);
        expect(reread.implementation, '> quote');

        await repository.deletePrinciple(created.id);

        expect(
          Directory(p.join(root.path, 'principles', created.id)).existsSync(),
          isFalse,
        );
      },
    );

    test(
      'given a group when saving it twice and deleting it then its principles stay, ungrouped',
      () async {
        final group = (await repository.savePrincipleGroup(
          const SavePrincipleGroupParamsEntity(
            title: 'Foundations',
            description: 'The basics',
          ),
        )).success;
        expect(group.id, 'foundations');

        final created = (await repository.createPrinciple(
          const CreatePrincipleParamsEntity(title: 'SOLID'),
        )).success;
        await repository.savePrinciple(
          SavePrincipleParamsEntity(
            id: created.id,
            title: 'SOLID',
            statement: '',
            explanation: '',
            implementation: '',
            status: PrincipleStatusEnum.active,
            groupId: group.id,
            importance: 80,
          ),
        );
        await repository.savePrincipleGroup(
          const SavePrincipleGroupParamsEntity(
            id: 'foundations',
            title: 'Foundations',
            description: 'Updated',
          ),
        );

        var catalog = (await repository.getPrinciples()).success;
        expect(catalog.groups.single.description, 'Updated');
        expect(catalog.principlesIn('foundations').single.importance, 80);

        await repository.deletePrincipleGroup('foundations');

        catalog = (await repository.getPrinciples()).success;
        expect(catalog.groups, isEmpty);
        expect(catalog.principlesIn(null).single.groupId, isNull);
      },
    );
  });

  group('writing suggestions', () {
    late Directory root;
    late String tracker;
    late PrincipleRepositoryImpl repository;

    void write(String relative, String content) {
      File(p.join(tracker, relative))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(content);
    }

    setUp(() {
      root = Directory.systemTemp.createTempSync('principle_suggestion_test');
      tracker = p.join(root.path, 'tracker');
      repository = PrincipleRepositoryImpl(
        TrackerDatasource(tracker),
        PrincipleDetailDatasource(
          TrackerDatasource(tracker),
          AlignmentDatasource(tracker),
          const _InlineIsolateDatasource(),
        ),
      );
      write(
        'principles/0001-enum-suffix/principle.json',
        '{"title": "Enums end with Enum", "statement": "enums end with Enum", '
            '"explanation": "Old why.", "implementation": "Code style.", '
            '"status": "active", "group": "style", "importance": 40}',
      );
      write('principles/WRITING.md', '# How to write a principle');
      write(
        'setups/app_template/setup.json',
        '{"id": "app_template", "template": "/p/app_template"}',
      );
    });

    tearDown(() => root.deleteSync(recursive: true));

    test(
      'given a principle when planning a writing improvement then the agent is told the rules, the principle, the main CLAUDE.md and where to write',
      () async {
        final brief = (await repository.planWritingImprovement(
          '0001-enum-suffix',
        )).success;

        expect(brief.writingRules, '# How to write a principle');
        expect(brief.agent.workingDirectory, root.path);
        expect(brief.agent.filesToldToRead, [
          p.join(tracker, 'principles', 'WRITING.md'),
          p.join(tracker, 'principles', '0001-enum-suffix', 'principle.json'),
          '/p/app_template/CLAUDE.md',
        ]);
        expect(
          brief.agent.prompt,
          contains(
            p.join(
              tracker,
              'principles',
              '0001-enum-suffix',
              'suggestion.json',
            ),
          ),
        );
        expect(
          File(
            p.join(
              tracker,
              'principles',
              '0001-enum-suffix',
              'suggestion.json',
            ),
          ).existsSync(),
          isFalse,
        );
      },
    );

    test(
      'given a suggestion when applying it then the text changes, the rest is kept and the suggestion goes away',
      () async {
        write(
          'principles/0001-enum-suffix/suggestion.json',
          '{"title": "Enum types end with Enum", "statement": "", '
              '"explanation": "New why.", "implementation": "", '
              '"exceptions": "- Generated code.", "summary": "Clearer."}',
        );

        final loaded = await repository.getPrinciple('0001-enum-suffix');
        expect(loaded.success.suggestion?.summary, 'Clearer.');

        final applied = (await repository.applySuggestion(
          '0001-enum-suffix',
        )).success;

        expect(applied.suggestion, isNull);
        expect(applied.principle.title, 'Enum types end with Enum');
        expect(applied.principle.statement, 'enums end with Enum');
        expect(applied.principle.explanation, 'New why.');
        expect(applied.principle.implementation, 'Code style.');
        expect(applied.principle.exceptions, '- Generated code.');
        expect(applied.principle.groupId, 'style');
        expect(applied.principle.importance, 40);
      },
    );

    test(
      'given a suggestion when discarding it then the principle is untouched',
      () async {
        write(
          'principles/0001-enum-suffix/suggestion.json',
          '{"title": "Other", "summary": "x"}',
        );

        final detail = (await repository.discardSuggestion(
          '0001-enum-suffix',
        )).success;

        expect(detail.suggestion, isNull);
        expect(detail.principle.title, 'Enums end with Enum');
      },
    );
  });
}
