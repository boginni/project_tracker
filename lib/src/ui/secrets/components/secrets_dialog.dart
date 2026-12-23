import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_secrets_entity.dart';
import '../controllers/secrets_action_enum.dart';
import '../controllers/secrets_controller.dart';
import '../controllers/secrets_store.dart';
import 'secrets_action_button_widget.dart';
import 'secrets_check_results_component.dart';
import 'secrets_failure_text_widget.dart';
import 'secrets_results_component.dart';
import 'secrets_files_component.dart';

class SecretsDialog extends StatelessWidget {
  const SecretsDialog({super.key, required this.controller});

  final SecretsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = controller.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;
        final secrets = switch (state) {
          SecretsStoreSuccessState(:final secrets) => secrets,
          _ => const <ProjectSecretsEntity>[],
        };

        final actionFailure = store.actionFailure;
        final lastAction = store.lastAction;
        final unsavedByProject = store.unsavedByProject;
        final title = store.isBulk || secrets.length != 1
            ? l10n.secrets
            : '${l10n.secrets} · ${secrets.single.project.name}';

        bool canRun(SecretsActionEnum action) =>
            store.isBusy == false && controller.targetsOf(action).isNotEmpty;

        return AlertDialog(
          title: Text(title),
          scrollable: true,
          content: SizedBox(
            width: 560,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                switch (state) {
                  SecretsStoreInitialState() ||
                  SecretsStoreLoadingState() => const LinearProgressIndicator(),
                  SecretsStoreFailureState(:final failure) =>
                    SecretsFailureTextWidget(failure: failure),
                  SecretsStoreSuccessState() => SecretsFilesComponent(
                    secrets: secrets,
                    isOpenedForMany: store.isBulk,
                  ),
                },

                if (store.isChecking) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                ],
                if (unsavedByProject != null) ...[
                  const Divider(height: 24),
                  SecretsCheckResultsComponent(
                    projects: store.projects,
                    unsavedPaths: unsavedByProject,
                    isOpenedForMany: store.isBulk,
                    onAdd: controller.addUnsaved,
                  ),
                ],

                SecretsResultsComponent(
                  failure: actionFailure,
                  action: lastAction,
                  transfers: store.transfers,
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: store.isBusy ? null : controller.check,
              icon: const Icon(Icons.search, size: 18),
              label: Text(l10n.check),
            ),
            SecretsActionButtonWidget(
              label: l10n.save,
              isEnabled: canRun(SecretsActionEnum.save),
              isRunning: store.runningAction == SecretsActionEnum.save,
              onPressed: () => controller.run(SecretsActionEnum.save),
            ),
            SecretsActionButtonWidget(
              label: l10n.install,
              isEnabled: canRun(SecretsActionEnum.install),
              isRunning: store.runningAction == SecretsActionEnum.install,
              onPressed: () => controller.run(SecretsActionEnum.install),
            ),
            SecretsActionButtonWidget(
              label: l10n.push,
              isEnabled: canRun(SecretsActionEnum.push),
              isRunning: store.runningAction == SecretsActionEnum.push,
              onPressed: () => controller.run(SecretsActionEnum.push),
            ),
            SecretsActionButtonWidget(
              label: l10n.pull,
              isEnabled: canRun(SecretsActionEnum.pull),
              isRunning: store.runningAction == SecretsActionEnum.pull,
              onPressed: () => controller.run(SecretsActionEnum.pull),
            ),
            TextButton(
              onPressed: store.isBusy
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }
}
