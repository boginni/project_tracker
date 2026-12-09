import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/proposal_detail_entity.dart';
import '../../../domain/dto/enums/fix_mode_enum.dart';

class ProposalDetailStore extends ChangeNotifier
    implements ValueListenable<ProposalDetailStoreState> {
  final documentController = TextEditingController();
  StreamSubscription<Result<void>>? changesSubscription;

  ProposalDetailStoreState _state = ProposalDetailStoreState.initial();
  Map<String, FixModeEnum> _selection = {};
  bool _isEditing = false;
  bool _isSaving = false;
  String? _loadedDocument;

  ProposalDetailStoreState get state => _state;

  Map<String, FixModeEnum> get selection => _selection;

  bool get isEditing => _isEditing;

  bool get isSaving => _isSaving;

  String? get loadedDocument => _loadedDocument;

  set selection(Map<String, FixModeEnum> value) {
    _selection = value;
    notifyListeners();
  }

  set state(ProposalDetailStoreState value) {
    _state = value;
    notifyListeners();
  }

  set isEditing(bool value) {
    _isEditing = value;
    notifyListeners();
  }

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  set loadedDocument(String? value) {
    _loadedDocument = value;
    notifyListeners();
  }

  @override
  ProposalDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    documentController.dispose();
    super.dispose();
  }
}

sealed class ProposalDetailStoreState {
  const ProposalDetailStoreState();

  factory ProposalDetailStoreState.initial() = ProposalDetailStoreInitialState;

  factory ProposalDetailStoreState.loading() = ProposalDetailStoreLoadingState;

  factory ProposalDetailStoreState.failure(Failure failure) =
      ProposalDetailStoreFailureState;

  factory ProposalDetailStoreState.success(ProposalDetailEntity detail) =
      ProposalDetailStoreSuccessState;
}

class ProposalDetailStoreInitialState extends ProposalDetailStoreState {
  const ProposalDetailStoreInitialState();
}

class ProposalDetailStoreLoadingState extends ProposalDetailStoreState {
  const ProposalDetailStoreLoadingState();
}

class ProposalDetailStoreFailureState extends ProposalDetailStoreState {
  const ProposalDetailStoreFailureState(this.failure);

  final Failure failure;
}

class ProposalDetailStoreSuccessState extends ProposalDetailStoreState {
  const ProposalDetailStoreSuccessState(this.detail);

  final ProposalDetailEntity detail;
}
