import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LayerFormStore extends ChangeNotifier
    implements ValueListenable<LayerFormStoreState> {
  final pathController = TextEditingController();
  final nameController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? _setupId;

  String? get setupId => _setupId;

  set setupId(String? value) {
    _setupId = value;
    notifyListeners();
  }

  LayerFormStoreState _state = LayerFormStoreState.idle();

  LayerFormStoreState get state => _state;

  set state(LayerFormStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  LayerFormStoreState get value => _state;

  @override
  void dispose() {
    pathController.dispose();
    nameController.dispose();
    super.dispose();
  }
}

sealed class LayerFormStoreState {
  const LayerFormStoreState();

  factory LayerFormStoreState.idle() = LayerFormStoreIdleState;

  factory LayerFormStoreState.loading() = LayerFormStoreLoadingState;

  factory LayerFormStoreState.failure(Failure failure) =
      LayerFormStoreFailureState;

  factory LayerFormStoreState.success() = LayerFormStoreSuccessState;
}

class LayerFormStoreIdleState extends LayerFormStoreState {
  const LayerFormStoreIdleState();
}

class LayerFormStoreLoadingState extends LayerFormStoreState {
  const LayerFormStoreLoadingState();
}

class LayerFormStoreFailureState extends LayerFormStoreState {
  const LayerFormStoreFailureState(this.failure);

  final Failure failure;
}

class LayerFormStoreSuccessState extends LayerFormStoreState {
  const LayerFormStoreSuccessState();
}
