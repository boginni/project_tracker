import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../story_detail/story_detail_route.dart';
import '../components/add_story_dialog.dart';
import '../components/workspace_board_failure_component.dart';
import '../components/workspace_board_success_component.dart';
import '../controllers/workspace_board_controller.dart';
import '../controllers/workspace_board_store.dart';

class WorkspaceBoardPage extends StatefulWidget {
  const WorkspaceBoardPage({
    super.key,
    required this.controller,
  });

  final WorkspaceBoardController controller;

  @override
  State<WorkspaceBoardPage> createState() => _WorkspaceBoardPageState();
}

class _WorkspaceBoardPageState extends State<WorkspaceBoardPage> {
  WorkspaceBoardController get controller => widget.controller;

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
    controller.stopWatchingChanges();
    super.dispose();
  }

  Future<void> init() async {
    controller.startWatchingChanges();
    await controller.init();
  }

  Future<void> onOpenStory(String storyId) async {
    await context.pushRoute(
      StoryDetailRoute(workspaceId: controller.id, id: storyId),
    );
    await controller.refresh();
  }

  Future<void> onAddStory() async {
    controller.startAddingStory();

    final id = await showDialog<String>(
      context: context,
      builder: (context) {
        return AddStoryDialog(
          store: controller.addStoryStore,
          onSubmit: controller.addStory,
        );
      },
    );

    if (id != null && mounted) {
      await onOpenStory(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller.store,
      builder: (context, state, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(switch (state) {
              WorkspaceBoardStoreSuccessState(:final board) =>
                board.workspace.name,
              _ => context.l10n.workspace,
            }),
            actions: [
              if (state case WorkspaceBoardStoreSuccessState(:final board)) ...[
                TextButton.icon(
                  onPressed: () =>
                      controller.openFile(board.workspace.goalsPath),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(context.l10n.goals),
                ),
                TextButton.icon(
                  onPressed: () =>
                      controller.openFile(board.workspace.constraintsPath),
                  icon: const Icon(Icons.rule),
                  label: Text(context.l10n.constraints),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onAddStory,
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.new_story),
                ),
                const SizedBox(width: 16),
              ],
            ],
          ),
          body: switch (state) {
            WorkspaceBoardStoreInitialState() => const Offstage(),
            WorkspaceBoardStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceBoardStoreFailureState(:final failure) =>
              WorkspaceBoardFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            WorkspaceBoardStoreSuccessState(:final board) =>
              WorkspaceBoardSuccessComponent(
                board: board,
                onOpenStory: onOpenStory,
              ),
          },
        );
      },
    );
  }
}
