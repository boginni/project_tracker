import 'dart:async';

import 'package:flutter/foundation.dart';

class WakaTimeSyncStore extends ChangeNotifier {
  Timer? timer;
  bool isSyncing = false;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
