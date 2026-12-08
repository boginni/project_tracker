import '../view/terminal_pane_labels.dart';

class TerminalDockLabels {
  const TerminalDockLabels({
    this.pane = const TerminalPaneLabels(),
    this.agents = 'Agents',
    this.runs = 'Runs',
    this.hideTerminals = 'Hide terminals',
    this.noTerminalsOpen = 'No terminals open',
    this.noRunsYet = 'No runs yet',
    this.couldNotStartTerminal = _couldNotStartTerminal,
    this.exited = _exited,
    this.closeTerminal = 'Close terminal',
    this.hotReload = 'Hot reload',
    this.hotRestart = 'Hot restart',
    this.openDevtools = 'Open DevTools',
    this.quit = 'Quit',
    this.runAgain = 'Run again',
  });

  final TerminalPaneLabels pane;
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

  static String _couldNotStartTerminal(Object failure) =>
      'Could not start the terminal: $failure';

  static String _exited(int exitCode) => 'Exited ($exitCode)';
}
