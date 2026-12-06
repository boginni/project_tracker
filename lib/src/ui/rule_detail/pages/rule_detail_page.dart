import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../components/rule_detail_failure_component.dart';
import '../components/rule_detail_success_component.dart';
import '../controllers/rule_detail_controller.dart';
import '../controllers/rule_detail_store.dart';

class RuleDetailPage extends StatefulWidget {
  const RuleDetailPage({
    super.key,
    required this.controller,
  });

  final RuleDetailController controller;

  @override
  State<RuleDetailPage> createState() => _RuleDetailPageState();
}

class _RuleDetailPageState extends State<RuleDetailPage> {
  RuleDetailController get controller => widget.controller;

  StreamSubscription<Result<void>>? changesSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }

  Future<void> init() async {
    changesSubscription = controller.watchChanges().listen(onChanges);
    await controller.init();
  }

  void onChanges(Result<void> result) {
    if (result.isFailure) {
      result.failure.throwError();
    }

    unawaited(controller.refresh());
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
            RuleDetailStoreInitialState() => const Offstage(),
            RuleDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            RuleDetailStoreFailureState(:final failure) =>
              RuleDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            RuleDetailStoreSuccessState(:final overview) =>
              RuleDetailSuccessComponent(overview: overview),
          };
        },
      ),
    );
  }
}
