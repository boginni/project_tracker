import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import 'shell_tab_enum.dart';

class ShellStore extends ChangeNotifier
    implements ValueListenable<ShellTabEnum> {
  ShellStore({
    ShellTabEnum initialTab = ShellTabEnum.agents,
  }) : _tab = initialTab;

  ShellTabEnum _tab;
  ShellTabEnum _lastOtherTab = ShellTabEnum.workspaces;
  final Set<ShellTabEnum> openedTabs = {};

  StreamSubscription<Result<void>>? changesSubscription;
  StreamSubscription<List<String>>? openProjectsSubscription;

  /// Null until the saved list is first read, so the projects already open
  /// then don't count as just opened.
  Set<String>? openProjectNames;

  ShellTabEnum get tab => _tab;

  set tab(ShellTabEnum value) {
    _tab = value;
    notifyListeners();
  }

  /// What the others destination goes back to.
  ShellTabEnum get lastOtherTab => _lastOtherTab;

  set lastOtherTab(ShellTabEnum value) {
    _lastOtherTab = value;
    notifyListeners();
  }

  void open(ShellTabEnum tab) {
    if (openedTabs.add(tab)) {
      notifyListeners();
    }
  }

  @override
  ShellTabEnum get value => _tab;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    unawaited(openProjectsSubscription?.cancel());
    super.dispose();
  }
}
