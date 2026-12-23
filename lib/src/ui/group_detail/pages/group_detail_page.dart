import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../project_detail/project_detail_route.dart';
import '../components/group_detail_empty_component.dart';
import '../components/group_detail_failure_component.dart';
import '../components/group_detail_success_component.dart';
import '../components/group_open_button_widget.dart';
import '../controllers/group_detail_controller.dart';
import '../controllers/group_detail_store.dart';

class GroupDetailPage extends StatefulWidget {
  const GroupDetailPage({super.key, required this.controller});

  final GroupDetailController controller;

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  GroupDetailController get controller => widget.controller;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.startWatching();
      controller.init();
    });
  }

  @override
  void dispose() {
    controller.stopWatching();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = controller.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;

        return Scaffold(
          appBar: AppBar(
            title: Text(switch (state) {
              GroupDetailStoreSuccessState(:final detail) => detail.group.name,
              _ => context.l10n.group,
            }),
            actions: [
              if (state is GroupDetailStoreSuccessState)
                GroupOpenButtonWidget(
                  isOpen: store.isOpenInAgents,
                  onToggle: controller.toggleOpenInAgents,
                ),
            ],
          ),
          body: switch (state) {
            GroupDetailStoreInitialState() => const SizedBox.shrink(),
            GroupDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            GroupDetailStoreEmptyState() => const GroupDetailEmptyComponent(),
            GroupDetailStoreFailureState(:final failure) =>
              GroupDetailFailureComponent(
                failure: failure,
                onRetry: controller.refresh,
              ),
            GroupDetailStoreSuccessState(:final detail) =>
              GroupDetailSuccessComponent(
                detail: detail,
                countsByPath: store.countsByPath,
                onOpenProject: (member) =>
                    context.pushRoute(ProjectDetailRoute(name: member.name)),
              ),
          },
        );
      },
    );
  }
}
