import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/harness_setup_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/project_group_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/tracked_project_entity.dart';
import 'package:project_tracker/src/external/datasources/harness_datasource.dart';
import 'package:project_tracker/src/external/datasources/tracker_datasource.dart';
import 'package:project_tracker/src/external/repositories/harness_tree_builder.dart';

class MockTrackerDatasource extends Mock implements TrackerDatasource {}

class MockHarnessDatasource extends Mock implements HarnessDatasource {}

void main() {
  late MockTrackerDatasource tracker;
  late MockHarnessDatasource harness;
  late HarnessTreeBuilder builder;

  final setupChanged = DateTime(2026, 12, 1);
  final groupChanged = DateTime(2026, 12, 3);

  setUp(() {
    tracker = MockTrackerDatasource();
    harness = MockHarnessDatasource();
    builder = HarnessTreeBuilder(tracker, harness);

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
    'given sync times when computing lineage then a newer layer makes it outdated',
    () async {
      when(() => tracker.getProjects()).thenAnswer((_) async => []);
      final tree = await builder.build();

      TrackedProjectEntity member(DateTime? syncedAt) => TrackedProjectEntity(
        name: 'violin_app',
        path: '/p/v',
        groupId: 'music',
        harnessSyncedAt: syncedAt,
      );

      expect(builder.lineageOf(member(null), tree).isOutdated, isTrue);
      expect(
        builder.lineageOf(member(DateTime(2026, 12, 2)), tree).isOutdated,
        isTrue,
      );
      expect(
        builder.lineageOf(member(DateTime(2026, 12, 4)), tree).isOutdated,
        isFalse,
      );
      expect(
        builder
            .lineageOf(const TrackedProjectEntity(name: 'x', path: '/x'), tree)
            .setup,
        isNull,
      );
    },
  );
}
