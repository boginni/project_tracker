import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/rule_overview_entity.dart';
import '../../rule_detail/rule_detail_route.dart';
import '../components/rules_empty_component.dart';
import '../components/rules_failure_component.dart';
import '../components/rules_success_component.dart';
import '../controllers/rules_controller.dart';
import '../controllers/rules_store.dart';

class RulesPage extends StatefulWidget {
  const RulesPage({
    super.key,
    required this.controller,
  });

  final RulesController controller;

  @override
  State<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends State<RulesPage> {
  RulesController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  Future<void> init() async {
    await controller.init();
  }

  Future<void> onTapRule(RuleOverviewEntity overview) async {
    await context.pushRoute(RuleDetailRoute(id: overview.rule.id));
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.rules),
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            RulesStoreInitialState() => const Offstage(),
            RulesStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            RulesStoreFailureState(:final failure) => RulesFailureComponent(
              failure: failure,
              onRetry: controller.retry,
            ),
            RulesStoreEmptyState() => const RulesEmptyComponent(),
            RulesStoreSuccessState(:final rules) => RulesSuccessComponent(
              rules: rules,
              onTap: onTapRule,
            ),
          };
        },
      ),
    );
  }
}
