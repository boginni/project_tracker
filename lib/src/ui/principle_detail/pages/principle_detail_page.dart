import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../shell/controller/shell_tab_enum.dart';
import '../../shell/shell_route.dart';
import '../components/delete_principle_dialog.dart';
import '../components/principle_detail_failure_component.dart';
import '../components/principle_detail_success_component.dart';
import '../components/improve_writing_dialog.dart';
import '../components/principle_form_component.dart';
import '../controllers/principle_detail_controller.dart';
import '../controllers/principle_detail_store.dart';

class PrincipleDetailPage extends StatefulWidget {
  const PrincipleDetailPage({
    super.key,
    required this.controller,
  });

  final PrincipleDetailController controller;

  @override
  State<PrincipleDetailPage> createState() => _PrincipleDetailPageState();
}

class _PrincipleDetailPageState extends State<PrincipleDetailPage> {
  PrincipleDetailController get controller => widget.controller;

  PrincipleDetailStore get store => controller.store;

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

  Future<void> onDelete(String title) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return DeletePrincipleDialog(title: title);
      },
    );

    if (isConfirmed != true) {
      return;
    }

    await controller.delete();

    final isDeleted = store.state is PrincipleDetailStoreEmptyState;

    if (isDeleted == false || !mounted) {
      return;
    }

    if (context.maybePop() == false) {
      context.goToRoute(ShellRoute(tab: ShellTabEnum.principles));
    }
  }

  Future<void> onImproveWriting() async {
    unawaited(controller.startImprovingWriting());
    await showDialog<void>(
      context: context,
      builder: (context) {
        return ImproveWritingDialog(
          store: controller.improveWritingStore,
          onToggleRules: controller.toggleWritingRules,
          onStart: () => controller.startWritingAgent(
            title: context.l10n.improve_writing,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.principles),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.state) {
            PrincipleDetailStoreInitialState() ||
            PrincipleDetailStoreEmptyState() => const Offstage(),
            PrincipleDetailStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            PrincipleDetailStoreFailureState(:final failure) =>
              PrincipleDetailFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            PrincipleDetailStoreSuccessState(:final detail)
                when store.isEditing =>
              PrincipleFormComponent(
                formKey: store.formKey,
                titleController: store.titleController,
                statementController: store.statementController,
                explanationController: store.explanationController,
                implementationController: store.implementationController,
                exceptionsController: store.exceptionsController,
                status: store.status,
                groups: detail.groups,
                groupId: store.groupId,
                isSaving: store.isSaving,
                onStatusChanged: controller.setStatus,
                onGroupChanged: controller.setGroup,
                onSave: controller.save,
                onCancel: controller.cancelEditing,
              ),
            PrincipleDetailStoreSuccessState(:final detail) =>
              PrincipleDetailSuccessComponent(
                detail: detail,
                importance: store.importance,
                isSaving: store.isSaving,
                onImportanceChanged: controller.dragImportance,
                onImportanceChangeEnd: controller.saveImportance,
                onEdit: controller.startEditing,
                onToggleStatus: controller.toggleStatus,
                onDelete: () => onDelete(detail.principle.title),
                onImproveWriting: onImproveWriting,
                suggestionDiffController: store.suggestionDiffController,
                onApplySuggestion: controller.applySuggestion,
                onDiscardSuggestion: controller.discardSuggestion,
              ),
          };
        },
      ),
    );
  }
}
