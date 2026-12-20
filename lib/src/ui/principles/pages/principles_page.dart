import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_principle_entity.dart';
import '../../../domain/dto/entities/principle_group_entity.dart';
import '../../alignment_detail/alignment_detail_route.dart';
import '../components/check_alignment_dialog.dart';
import '../components/delete_principle_group_dialog.dart';
import '../components/principle_group_dialog.dart';
import '../../principle_detail/principle_detail_route.dart';
import '../components/new_principle_dialog.dart';
import '../components/principles_empty_component.dart';
import '../components/principles_failure_component.dart';
import '../components/principles_success_component.dart';
import '../controllers/principles_controller.dart';
import '../controllers/principles_store.dart';

class PrinciplesPage extends StatefulWidget {
  const PrinciplesPage({
    super.key,
    required this.controller,
  });

  final PrinciplesController controller;

  @override
  State<PrinciplesPage> createState() => _PrinciplesPageState();
}

class _PrinciplesPageState extends State<PrinciplesPage> {
  PrinciplesController get controller => widget.controller;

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

  Future<void> onTapPrinciple(HarnessPrincipleEntity principle) async {
    await context.pushRoute(PrincipleDetailRoute(id: principle.id));
    await controller.refresh();
  }

  Future<void> onNewPrinciple() async {
    controller.startCreating();

    final id = await showDialog<String>(
      context: context,
      builder: (context) {
        return NewPrincipleDialog(
          store: controller.newPrincipleStore,
          onSubmit: controller.createPrinciple,
        );
      },
    );

    if (id != null && mounted) {
      await context.pushRoute(PrincipleDetailRoute(id: id));
      await controller.refresh();
    }
  }

  Future<void> onCheckAlignment() async {
    unawaited(controller.startCheckingAlignment());

    final id = await showDialog<String>(
      context: context,
      builder: (context) {
        return CheckAlignmentDialog(
          store: controller.checkAlignmentStore,
          onSetupChanged: controller.selectAlignmentSetup,
          onToggleProcedure: controller.toggleAlignmentProcedure,
          onStart: () => controller.startAlignment(
            title: context.l10n.alignment_check,
          ),
        );
      },
    );

    if (id != null && mounted) {
      await onOpenAlignment(id);
    }
  }

  Future<void> onOpenAlignment(String id) async {
    await context.pushRoute(AlignmentDetailRoute(id: id));
    await controller.refresh();
  }

  Future<void> onNewGroup() async {
    controller.startCreatingGroup();
    await _showGroupDialog();
  }

  Future<void> onEditGroup(PrincipleGroupEntity group) async {
    controller.startEditingGroup(group);
    await _showGroupDialog();
  }

  Future<void> _showGroupDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return PrincipleGroupDialog(
          store: controller.groupStore,
          onSubmit: controller.saveGroup,
        );
      },
    );
  }

  Future<void> onDeleteGroup(PrincipleGroupEntity group) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return DeletePrincipleGroupDialog(title: group.title);
      },
    );

    if (isConfirmed ?? false) {
      await controller.deleteGroup(group.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.principles),
        actions: [
          OutlinedButton.icon(
            onPressed: onCheckAlignment,
            icon: const Icon(Icons.fact_check_outlined),
            label: Text(context.l10n.check_alignment),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onNewGroup,
            icon: const Icon(Icons.create_new_folder_outlined),
            label: Text(context.l10n.new_group),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onNewPrinciple,
            icon: const Icon(Icons.add),
            label: Text(context.l10n.new_principle),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            PrinciplesStoreInitialState() => const Offstage(),
            PrinciplesStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            PrinciplesStoreFailureState(:final failure) =>
              PrinciplesFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            PrinciplesStoreEmptyState() => const PrinciplesEmptyComponent(),
            PrinciplesStoreSuccessState(:final catalog) =>
              PrinciplesSuccessComponent(
                catalog: catalog,
                onTap: onTapPrinciple,
                onEditGroup: onEditGroup,
                onDeleteGroup: onDeleteGroup,
                onOpenAlignment: onOpenAlignment,
              ),
          };
        },
      ),
    );
  }
}
