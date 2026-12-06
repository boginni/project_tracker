import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_group_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';
import 'package:project_tracker/src/external/datasources/harness_history_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/harness_tree_builder.dart';

class MockTrackerDatasource extends Mock implements TrackerDatasource {}

class MockHarnessDatasource extends Mock implements HarnessDatasource {}

class MockHarnessHistoryDatasource extends Mock
    implements HarnessHistoryDatasource {}

void main() {
  late MockTrackerDatasource tracker;
  late MockHarnessDatasource harness;
  late MockHarnessHistoryDatasource history;
  late HarnessTreeBuilder builder;

  final setupChanged = DateTime(2026, 12, 1);
  final groupChanged = DateTime(2026, 12, 3);

  setUp(() {
    tracker = MockTrackerDatasource();
    harness = MockHarnessDatasource();
    history = MockHarnessHistoryDatasource();
    builder = HarnessTreeBuilder(tracker, harness, history);

    when(() => tracker.getSetups()).thenAnswer(
      (_) async => const [
        HarnessSetupEntity(
          id: 'app_template',
          name: 'app_template',
          templateDirectory: '/p/app_template',
        ),
      ],
    );
    when(() => tracker.getGroups()).thenAnswer(
      (_) async => const [
        ProjectGroupEntity(
          id: 'music',
          name: 'music',
          setupId: 'app_template',
          directory: '/t/groups/music',
        ),
      ],
    );
    when(
      () => harness.modifiedAt('/p/app_template/CLAUDE.md'),
    ).thenReturn(setupChanged);
    when(
      () => harness.modifiedAt('/t/groups/music/CLAUDE.md'),
    ).thenReturn(groupChanged);
  });

  test(
    'given projects at every layer when building then they nest under their parents',
    () async {
      when(() => tracker.getProjects()).thenAnswer(
        (_) async => const [
          TrackedProjectEntity(
            name: 'violin_app',
            path: '/p/v',
            groupId: 'music',
          ),
          TrackedProjectEntity(
            name: 'gamerpg',
            path: '/p/g',
            setupId: 'app_template',
          ),
          TrackedProjectEntity(name: 'loose', path: '/p/l'),
          TrackedProjectEntity(name: 'orphan', path: '/p/o', groupId: 'gone'),
        ],
      );

      final tree = await builder.build();

      final setup = tree.setups.single;
      expect(setup.groups.single.projects.map((p) => p.name), ['violin_app']);
      expect(setup.projects.map((p) => p.name), ['gamerpg']);
      expect(tree.unassignedProjects.map((p) => p.name), ['loose', 'orphan']);
    },
  );

  test(
    'given synced versions when computing lineage then versions of its layers since then make it outdated',
    () async {
      when(() => tracker.getProjects()).thenAnswer((_) async => []);
      when(
        () => history.versionsSince('old', [
          'setups/app_template',
          'groups/music',
        ]),
      ).thenAnswer((_) async => 2);
      when(
        () => history.versionsSince('head', [
          'setups/app_template',
          'groups/music',
        ]),
      ).thenAnswer((_) async => 0);
      when(
        () => history.versionsSince('gone', any()),
      ).thenAnswer((_) async => null);
      final tree = await builder.build();

      TrackedProjectEntity member(String? version) => TrackedProjectEntity(
        name: 'violin_app',
        path: '/p/v',
        groupId: 'music',
        harnessVersion: version,
      );

      final never = await builder.lineageOf(member(null), tree);
      final behind = await builder.lineageOf(member('old'), tree);
      final current = await builder.lineageOf(member('head'), tree);
      final unknown = await builder.lineageOf(member('gone'), tree);
      final untracked = await builder.lineageOf(
        const TrackedProjectEntity(name: 'x', path: '/x'),
        tree,
      );

      expect(never.neverSynced, isTrue);
      expect(never.isOutdated, isTrue);
      expect(behind.versionsBehind, 2);
      expect(behind.isOutdated, isTrue);
      expect(current.isOutdated, isFalse);
      expect(unknown.neverSynced, isTrue);
      expect(untracked.setup, isNull);
      expect(untracked.isOutdated, isFalse);
    },
  );
}
