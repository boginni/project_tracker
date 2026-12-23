import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/wakatime_today_entity.dart';

class WakaTimeStore extends ChangeNotifier
    implements ValueListenable<WakaTimeStoreState> {
  WakaTimeStoreState _state = WakaTimeStoreState.initial();

  WakaTimeStoreState get state => _state;

  set state(WakaTimeStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WakaTimeStoreState get value => _state;
}

sealed class WakaTimeStoreState {
  const WakaTimeStoreState();

  factory WakaTimeStoreState.initial() = WakaTimeStoreInitialState;

  factory WakaTimeStoreState.loading() = WakaTimeStoreLoadingState;

  factory WakaTimeStoreState.failure(Failure failure) =
      WakaTimeStoreFailureState;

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

class WakaTimeStoreSuccessState extends WakaTimeStoreState {
  const WakaTimeStoreSuccessState(this.today);

  final WakaTimeTodayEntity today;
}
