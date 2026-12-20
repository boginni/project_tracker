import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

/// No screen: what the dispatcher needs between `tracker/` changes.
class WorkspaceDispatchStore extends ChangeNotifier {
  StreamSubscription<Result<void>>? changesSubscription;
  bool isDispatching = false;
  bool hasPendingDispatch = false;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    super.dispose();
  }
}
