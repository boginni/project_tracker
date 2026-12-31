import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/run_option_entity.dart';
import '../controllers/open_project_store.dart';
import 'run_device_card_widget.dart';
import 'run_option_logo_widget.dart';

/// A card's Run menu: the device, then each run option or group, with run,
/// run again and stop.
class ProjectRunMenuWidget extends StatelessWidget {
  const ProjectRunMenuWidget({
    super.key,
    required this.card,
    required this.isRunning,
    required this.onOpen,
    required this.onRun,
    required this.onRerun,
    required this.onStop,
    required this.onEditRunOptions,
    required this.onSetUp,
    required this.onStopSetup,
    required this.isSettingUp,
    required this.onEditSetupSteps,
    required this.onOpenDevices,
    required this.onSelectDevice,
  });

  final OpenProjectStore card;
  final bool Function(RunOptionEntity option) isRunning;
  final VoidCallback onOpen;
  final ValueSetter<RunOptionEntity> onRun;
  final ValueSetter<RunOptionEntity> onRerun;
  final ValueSetter<RunOptionEntity> onStop;
  final VoidCallback onEditRunOptions;
  final VoidCallback onSetUp;
  final VoidCallback onStopSetup;
  final bool isSettingUp;
  final VoidCallback onEditSetupSteps;
  final VoidCallback onOpenDevices;
  final ValueSetter<String> onSelectDevice;

  static const menuWidth = 280.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: card,
      builder: (context, child) {
        final runOptions = card.runOptions;

        return MenuAnchor(
          controller: card.runMenuController,
          onOpen: onOpen,
          menuChildren: [
            RunDeviceCardWidget(
              card: card,
              width: menuWidth,
              onOpenDevices: onOpenDevices,
              onSelectDevice: onSelectDevice,
            ),

            if (runOptions == null)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: menuWidth,
                  child: LinearProgressIndicator(),
                ),
              ),

            for (final (title, options) in [
              (
                l10n.groups,
                [...?runOptions?.where((option) => option.isGroup)],
              ),
              (
                l10n.individual_runs,
                [...?runOptions?.where((option) => option.isGroup == false)],
              ),
            ])
              if (options.isNotEmpty) ...[
                _SectionTitle(title: title),
                for (final option in options)
                  _RunOptionItem(
                    option: option,
                    isRunning: isRunning(option),
                    onRun: () => onRun(option),
                    onRerun: () => onRerun(option),
                    onStop: () => onStop(option),
                  ),
              ],

            const Divider(height: 1),
            MenuItemButton(
              leadingIcon: const Icon(Icons.construction),
              trailingIcon: isSettingUp
                  ? IconButton(
                      tooltip: l10n.stop,
                      onPressed: onStopSetup,
                      icon: Icon(
                        Icons.stop,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  : null,
              onPressed: onSetUp,
              child: Text(l10n.set_up_project),
            ),
            const Divider(height: 1),
            MenuItemButton(
              leadingIcon: const Icon(Icons.tune),
              onPressed: onEditRunOptions,
              child: Text(l10n.run_options),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.checklist),
              onPressed: onEditSetupSteps,
              child: Text(l10n.setup_steps),
            ),
          ],
          builder: (context, menu, child) {
            return TextButton.icon(
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.run),
            );
          },
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _RunOptionItem extends StatelessWidget {
  const _RunOptionItem({
    required this.option,
    required this.isRunning,
    required this.onRun,
    required this.onRerun,
    required this.onStop,
  });

  final RunOptionEntity option;
  final bool isRunning;
  final VoidCallback onRun;
  final VoidCallback onRerun;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return MenuItemButton(
      closeOnActivate: false,
      leadingIcon: RunOptionLogoWidget(kind: option.kind),
      onPressed: onRun,
      trailingIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isRunning)
            IconButton(
              tooltip: l10n.run_again,
              onPressed: onRerun,
              icon: const Icon(Icons.replay),
            )
          else
            IconButton(
              tooltip: l10n.run,
              onPressed: onRun,
              icon: const Icon(Icons.play_arrow),
            ),
          IconButton(
            tooltip: l10n.stop,
            onPressed: isRunning ? onStop : null,
            icon: Icon(
              Icons.stop,
              color: isRunning ? colorScheme.error : null,
            ),
          ),
        ],
      ),
      child: SizedBox(
        width: ProjectRunMenuWidget.menuWidth,
        child: Row(
          spacing: 8,
          children: [
            Flexible(
              child: Text(
                option.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isRunning)
              Icon(Icons.circle, size: 8, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
