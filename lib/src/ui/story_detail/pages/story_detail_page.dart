import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/story_detail_failure_component.dart';
import '../components/story_detail_success_component.dart';
import '../controllers/story_detail_controller.dart';
import '../controllers/story_detail_store.dart';

class StoryDetailPage extends StatefulWidget {
  const StoryDetailPage({
    super.key,
    required this.controller,
  });

  final StoryDetailController controller;

  @override
  State<StoryDetailPage> createState() => _StoryDetailPageState();
}

class _StoryDetailPageState extends State<StoryDetailPage> {
  StoryDetailController get controller => widget.controller;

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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        final store = controller.store;
        final state = store.state;

        return Scaffold(
          appBar: AppBar(
            title: Text(switch (state) {
              StoryDetailStoreSuccessState(:final detail) =>
                '${detail.workspace.name} · ${detail.story.title}',
              _ => context.l10n.story,
            }),
            actions: [
              if (state case StoryDetailStoreSuccessState(:final detail))
                IconButton(
                  tooltip: context.l10n.open_folder,
                  onPressed: () => controller.openFile(detail.story.directory),
                  icon: const Icon(Icons.folder_open),
                ),
              IconButton(
                tooltip: context.l10n.refresh,
                onPressed: controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: switch (state) {
            StoryDetailStoreInitialState() => const Offstage(),
            StoryDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            StoryDetailStoreFailureState(:final failure) =>
              StoryDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            StoryDetailStoreSuccessState(:final detail) =>
              StoryDetailSuccessComponent(
                detail: detail,
                store: store,
                onSendToProductOwner: controller.sendToProductOwner,
                onApproveStory: controller.approveStory,
                onRequestStoryChanges: controller.requestStoryChanges,
                onApprovePlan: controller.approvePlan,
                onRequestPlanChanges: controller.requestPlanChanges,
                onResumeAgent: controller.resumeAgent,
                onCompleteStory: controller.completeStory,
                onToggleBrief: controller.toggleBrief,
                onStartAnswering: controller.startAnswering,
                onCancelAnswering: controller.cancelAnswering,
                onAnswer: controller.answerTask,
                onOpenFile: controller.openFile,
              ),
          },
        );
      },
    );
  }
}
