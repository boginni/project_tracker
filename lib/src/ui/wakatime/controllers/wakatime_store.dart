import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/wakatime_today_entity.dart';

class WakaTimeStore extends ChangeNotifier
    implements ValueListenable<WakaTimeStoreState> {
  WakaTimeStoreState _state = WakaTimeStoreState.initial();

  bool _isSavingKey = false;
  bool _isKeyRefused = false;

  final keyFormKey = GlobalKey<FormState>();
  final keyController = TextEditingController();

  bool get isSavingKey => _isSavingKey;

  set isSavingKey(bool isSaving) {
    _isSavingKey = isSaving;
    notifyListeners();
  }

  bool get isKeyRefused => _isKeyRefused;

  set isKeyRefused(bool isRefused) {
    _isKeyRefused = isRefused;
    notifyListeners();
  }

  WakaTimeStoreState get state => _state;

  set state(WakaTimeStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WakaTimeStoreState get value => _state;

  @override
  void dispose() {
    keyController.dispose();
    super.dispose();
  }
}

sealed class WakaTimeStoreState {
  const WakaTimeStoreState();

  factory WakaTimeStoreState.initial() = WakaTimeStoreInitialState;

  factory WakaTimeStoreState.loading() = WakaTimeStoreLoadingState;

  factory WakaTimeStoreState.failure(Failure failure) =
      WakaTimeStoreFailureState;

  factory WakaTimeStoreState.keyMissing() = WakaTimeStoreKeyMissingState;

  factory WakaTimeStoreState.success(WakaTimeTodayEntity today) =
      WakaTimeStoreSuccessState;
}

class WakaTimeStoreInitialState extends WakaTimeStoreState {
  const WakaTimeStoreInitialState();
}

class WakaTimeStoreLoadingState extends WakaTimeStoreState {
  const WakaTimeStoreLoadingState();
}

class WakaTimeStoreFailureState extends WakaTimeStoreState {
  const WakaTimeStoreFailureState(this.failure);

  final Failure failure;
}

class WakaTimeStoreKeyMissingState extends WakaTimeStoreState {
  const WakaTimeStoreKeyMissingState();
}

class WakaTimeStoreSuccessState extends WakaTimeStoreState {
  const WakaTimeStoreSuccessState(this.today);

  final WakaTimeTodayEntity today;
}
