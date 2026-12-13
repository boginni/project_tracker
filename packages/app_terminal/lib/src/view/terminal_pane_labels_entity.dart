class TerminalPaneLabelsEntity {
  const TerminalPaneLabelsEntity({
    this.copy = 'Copy',
    this.paste = 'Paste',
    this.selectAll = 'Select all',
    this.outputPausedWhileSelecting = 'Output paused while text is selected',
    this.resume = 'Resume',
    this.jumpToBottom = 'Jump to bottom',
    this.typeAndPressEnter =
        'Type and press Enter to send (Shift+Enter: new line, ↑: history)',
    this.send = 'Send',
  });

  final String copy;
  final String paste;
  final String selectAll;
  final String outputPausedWhileSelecting;
  final String resume;
  final String jumpToBottom;
  final String typeAndPressEnter;
  final String send;
}
