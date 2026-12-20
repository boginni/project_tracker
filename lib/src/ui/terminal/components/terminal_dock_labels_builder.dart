import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/widgets.dart';

import 'terminal_pane_labels_builder.dart';

TerminalDockLabelsEntity terminalDockLabels(BuildContext context) =>
    TerminalDockLabelsEntity(
      pane: terminalPaneLabels(context),
      agents: context.l10n.agents,
      runs: context.l10n.runs,
      hideTerminals: context.l10n.hide_the_agents_drawer,
      noTerminalsOpen: context.l10n.no_terminals_open,
      noRunsYet: context.l10n.no_runs_yet_hint,
      couldNotStartTerminal: context.l10n.could_not_start_terminal_x,
      exited: context.l10n.exited_x,
      closeTerminal: context.l10n.close_terminal,
      hotReload: context.l10n.hot_reload,
      hotRestart: context.l10n.hot_restart,
      openDevtools: context.l10n.open_devtools,
      quit: context.l10n.quit,
      runAgain: context.l10n.run_again,
      backToAgents: context.l10n.back_to_agents,
      close: context.l10n.close,
      running: context.l10n.running,
    );
