import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import 'shell_tab_enum.dart';

class ShellStore extends ChangeNotifier implements ValueListenable<ShellTab> {
  ShellStore({
    ShellTab initialTab = ShellTab.projects,
  }) : _tab = initialTab;

  ShellTab _tab;

  StreamSubscription<Result<void>>? changesSubscription;

  ShellTab get tab => _tab;

  set tab(ShellTab value) {
    _tab = value;
    notifyListeners();
  }

  @override
  ShellTab get value => _tab;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }
}
