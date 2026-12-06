import 'package:flutter/foundation.dart';

import 'shell_tab_enum.dart';

class ShellStore extends ChangeNotifier implements ValueListenable<ShellTab> {
  ShellStore({
    ShellTab initialTab = ShellTab.projects,
  }) : _tab = initialTab;

  ShellTab _tab;

  ShellTab get tab => _tab;

  set tab(ShellTab value) {
    _tab = value;
    notifyListeners();
  }

  @override
  ShellTab get value => _tab;
}
