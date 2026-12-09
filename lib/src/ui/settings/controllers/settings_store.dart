import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/chat_settings_entity.dart';

class SettingsStore extends ChangeNotifier
    implements ValueListenable<SettingsStoreState> {
  SettingsStoreState _state = SettingsStoreState.initial();
  bool _isSaving = false;

  SettingsStoreState get state => _state;

  bool get isSaving => _isSaving;

  set state(SettingsStoreState value) {
    _state = value;
    notifyListeners();
  }

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  @override
  SettingsStoreState get value => _state;
}

sealed class SettingsStoreState {
  const SettingsStoreState();

  factory SettingsStoreState.initial() = SettingsStoreInitialState;

  factory SettingsStoreState.loading() = SettingsStoreLoadingState;

  factory SettingsStoreState.failure(Failure failure) =
      SettingsStoreFailureState;

  factory SettingsStoreState.success(ChatSettingsEntity chat) =
      SettingsStoreSuccessState;
}

class SettingsStoreInitialState extends SettingsStoreState {
  const SettingsStoreInitialState();
}

class SettingsStoreLoadingState extends SettingsStoreState {
  const SettingsStoreLoadingState();
}

class SettingsStoreFailureState extends SettingsStoreState {
  const SettingsStoreFailureState(this.failure);

  final Failure failure;
}

class SettingsStoreSuccessState extends SettingsStoreState {
  const SettingsStoreSuccessState(this.chat);

  final ChatSettingsEntity chat;
}
