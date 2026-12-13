import 'package:app_l10n/app_l10n.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:flutter/widgets.dart';

TerminalPaneLabelsEntity terminalPaneLabels(BuildContext context) =>
    TerminalPaneLabelsEntity(
      copy: context.l10n.copy,
      paste: context.l10n.paste,
      selectAll: context.l10n.select_all,
      outputPausedWhileSelecting:
          context.l10n.output_paused_while_text_is_selected,
      resume: context.l10n.resume,
      jumpToBottom: context.l10n.jump_to_bottom,
      typeAndPressEnter: context.l10n.type_and_press_enter_to_send,
      send: context.l10n.send,
    );
