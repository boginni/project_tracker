import '../view/terminal_pane_labels_entity.dart';

class TerminalDockLabelsEntity {
  const TerminalDockLabelsEntity({
    this.pane = const TerminalPaneLabelsEntity(),
    this.agents = 'Agents',
    this.runs = 'Runs',
    this.hideTerminals = 'Hide terminals',
    this.noTerminalsOpen = 'No terminals open',
    this.noRunsYet = 'No runs yet',
    this.couldNotStartTerminal = _couldNotStartTerminal,
    this.exited = _exitedLabel,
    this.closeTerminal = 'Close terminal',
    this.hotReload = 'Hot reload',
    this.hotRestart = 'Hot restart',
    this.openDevtools = 'Open DevTools',
    this.quit = 'Quit',
    this.runAgain = 'Run again',
    this.backToAgents = 'Back to agents',
    this.close = 'Close',
    this.running = 'Running',
  });

  final TerminalPaneLabelsEntity pane;
  final String agents;
  final String runs;
  final String hideTerminals;
  final String noTerminalsOpen;
  final String noRunsYet;
  final String Function(Object failure) couldNotStartTerminal;
  final String Function(int exitCode) exited;
  final String closeTerminal;
  final String hotReload;
  final String hotRestart;
  final String openDevtools;
  final String quit;
  final String runAgain;
  final String backToAgents;
  final String close;
  final String running;

  static String _couldNotStartTerminal(Object failure) =>
      'Could not start the terminal: $failure';

  static String _exitedLabel(int exitCode) => 'Exited ($exitCode)';
}
