import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import 'shell_tab_enum.dart';

class ShellStore extends ChangeNotifier
    implements ValueListenable<ShellTabEnum> {
  ShellStore({
    ShellTabEnum initialTab = ShellTabEnum.projects,
  }) : _tab = initialTab;

  ShellTabEnum _tab;
  final Set<ShellTabEnum> openedTabs = {};

  StreamSubscription<Result<void>>? changesSubscription;

  ShellTabEnum get tab => _tab;

  set tab(ShellTabEnum value) {
    _tab = value;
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
    super.dispose();
  }
}
