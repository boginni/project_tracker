import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/account_project_entity.dart';
import '../controllers/account_projects_store.dart';
import 'account_projects_empty_component.dart';
import 'account_projects_failure_component.dart';
import 'account_projects_success_component.dart';

class AccountProjectsDialog extends StatelessWidget {
  const AccountProjectsDialog({
    super.key,
    required this.store,
    required this.onToggle,
    required this.onToggleAll,
    required this.onSave,
    required this.onAdd,
    required this.onClone,
    required this.onSignIn,
    required this.onRetry,
  });

  final AccountProjectsStore store;
  final ValueSetter<AccountProjectEntity> onToggle;
  final VoidCallback onToggleAll;
  final VoidCallback onSave;
  final VoidCallback onAdd;
  final VoidCallback onClone;
  final VoidCallback onSignIn;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;
        final canSave =
            store.isBusy == false &&
            (state is AccountProjectsStoreSuccessState ||
                state is AccountProjectsStoreEmptyState);
        final selectedCount = store.selectedNames.length;
        final addCount = store.projectsToAdd.length;

        return AlertDialog(
          title: Text(l10n.account_projects),
          content: SizedBox(
            width: 640,
            height: 480,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.keep_your_projects_in_your_account_message,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (store.isBusy)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
                Expanded(
                  child: switch (state) {
                    AccountProjectsStoreInitialState() => const SizedBox(),
                    AccountProjectsStoreLoadingState() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    AccountProjectsStoreEmptyState() =>
                      const AccountProjectsEmptyComponent(),
                    AccountProjectsStoreFailureState(:final failure) => Center(
                      child: AccountProjectsFailureComponent(
                        failure: failure,
                        onSignIn: onSignIn,
                        onRetry: onRetry,
                      ),
                    ),
                    AccountProjectsStoreSuccessState(:final projects) =>
                      AccountProjectsSuccessComponent(
                        projects: projects,
                        selectedNames: store.selectedNames,
                        cloneResults: store.cloneResults,
                        isBusy: store.isBusy,
                        onToggle: onToggle,
                        onToggleAll: onToggleAll,
                      ),
                  },
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton.icon(
              onPressed: canSave ? onSave : null,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: Text(l10n.save_this_machines_projects),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
            Tooltip(
              message: l10n.add_without_cloning,
              child: FilledButton.tonalIcon(
                onPressed: addCount > 0 && store.isBusy == false ? onAdd : null,
                icon: const Icon(Icons.playlist_add),
                label: Text(l10n.add_x(addCount)),
              ),
            ),
            FilledButton.icon(
              onPressed: selectedCount > 0 && store.isBusy == false
                  ? onClone
                  : null,
              icon: const Icon(Icons.download),
              label: Text(l10n.clone_x(selectedCount)),
            ),
          ],
        );
      },
    );
  }
}
