import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/harness_proposal_entity.dart';
import '../../proposal_detail/proposal_detail_route.dart';
import '../components/add_proposal_dialog.dart';
import '../components/proposals_empty_component.dart';
import '../components/proposals_failure_component.dart';
import '../components/proposals_success_component.dart';
import '../components/write_proposal_dialog.dart';
import '../controllers/proposals_controller.dart';
import '../controllers/proposals_store.dart';

class ProposalsPage extends StatefulWidget {
  const ProposalsPage({
    super.key,
    required this.controller,
  });

  final ProposalsController controller;

  @override
  State<ProposalsPage> createState() => _ProposalsPageState();
}

class _ProposalsPageState extends State<ProposalsPage> {
  ProposalsController get controller => widget.controller;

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

  Future<void> onTapProposal(HarnessProposalEntity proposal) async {
    await context.pushRoute(ProposalDetailRoute(id: proposal.id));
    await controller.refresh();
  }

  Future<void> onWriteProposal() async {
    controller.startWriting();

    final id = await showDialog<String>(
      context: context,
      builder: (context) {
        return WriteProposalDialog(
          store: controller.writeProposalStore,
          onSubmit: controller.writeProposal,
        );
      },
    );

    if (id != null && mounted) {
      await context.pushRoute(ProposalDetailRoute(id: id));
      await controller.refresh();
    }
  }

  Future<void> onAddProposal() async {
    controller.startAdding();

    final id = await showDialog<String>(
      context: context,
      builder: (context) {
        return AddProposalDialog(
          store: controller.addProposalStore,
          onSubmit: controller.addProposal,
        );
      },
    );

    if (id != null && mounted) {
      await context.pushRoute(ProposalDetailRoute(id: id));
      await controller.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.proposals),
        actions: [
          TextButton.icon(
            onPressed: onAddProposal,
            icon: const Icon(Icons.file_open_outlined),
            label: Text(context.l10n.import_a_file),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onWriteProposal,
            icon: const Icon(Icons.edit_note),
            label: Text(context.l10n.write_a_proposal),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            ProposalsStoreInitialState() => const Offstage(),
            ProposalsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProposalsStoreFailureState(:final failure) =>
              ProposalsFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            ProposalsStoreEmptyState() => const ProposalsEmptyComponent(),
            ProposalsStoreSuccessState(:final proposals) =>
              ProposalsSuccessComponent(
                proposals: proposals,
                onTap: onTapProposal,
              ),
          };
        },
      ),
    );
  }
}
