import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/repositories/rule_repository.dart';
import 'package:project_tracker/src/domain/repositories/tracker_watch_repository.dart';
import 'package:project_tracker/src/ui/rule_detail/controllers/rule_detail_controller.dart';
import 'package:project_tracker/src/ui/rule_detail/controllers/rule_detail_store.dart';

class _MockRuleRepository extends Mock implements RuleRepository {}

class _MockTrackerWatchRepository extends Mock
    implements TrackerWatchRepository {}

void main() {
  late StreamController<Result<void>> changes;
  late _MockTrackerWatchRepository watchRepository;
  late RuleDetailStore store;
  late RuleDetailController controller;

  setUp(() {
    changes = StreamController<Result<void>>.broadcast();
    watchRepository = _MockTrackerWatchRepository();
    when(watchRepository.watchChanges).thenAnswer((_) => changes.stream);
    store = RuleDetailStore();
    controller = RuleDetailController(
      _MockRuleRepository(),
      watchRepository,
      id: '0001-x',
      store: store,
    );
  });

  tearDown(() => changes.close());

  test(
    'given watching twice when starting then the store keeps one subscription',
    () {
      controller.startWatchingChanges();
      final subscription = store.changesSubscription;
      controller.startWatchingChanges();

      expect(subscription, isNotNull);
      expect(store.changesSubscription, same(subscription));
      verify(watchRepository.watchChanges).called(1);
    },
  );

  test(
    'given a subscription when stopping then the store no longer holds it',
    () {
      controller.startWatchingChanges();
      controller.stopWatchingChanges();

      expect(store.changesSubscription, isNull);
      expect(changes.hasListener, isFalse);
    },
  );
}
