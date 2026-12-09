import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:markdown_diff/markdown_diff.dart';

import '../../../domain/dto/entities/principle_detail_entity.dart';
import '../../../domain/dto/enums/principle_status_enum.dart';

class PrincipleDetailStore extends ChangeNotifier
    implements ValueListenable<PrincipleDetailStoreState> {
  final titleController = TextEditingController();
  final statementController = TextEditingController();
  final explanationController = TextEditingController();
  final implementationController = TextEditingController();
  final exceptionsController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final suggestionDiffController = MarkdownDiffController();
  StreamSubscription<Result<void>>? changesSubscription;

  PrincipleDetailStoreState _state = PrincipleDetailStoreState.initial();
  bool _isEditing = false;
  bool _isSaving = false;
  PrincipleStatusEnum _status = PrincipleStatusEnum.inactive;
  String? _groupId;
  double _importance = 50;

  PrincipleDetailStoreState get state => _state;

  bool get isEditing => _isEditing;

  bool get isSaving => _isSaving;

  PrincipleStatusEnum get status => _status;

  String? get groupId => _groupId;

  double get importance => _importance;

  set groupId(String? value) {
    _groupId = value;
    notifyListeners();
  }

  set importance(double value) {
    _importance = value;
    notifyListeners();
  }

  set state(PrincipleDetailStoreState value) {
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

  set status(PrincipleStatusEnum value) {
    _status = value;
    notifyListeners();
  }

  @override
  PrincipleDetailStoreState get value => _state;

  @override
  void dispose() {
    unawaited(changesSubscription?.cancel());
    titleController.dispose();
    statementController.dispose();
    explanationController.dispose();
    implementationController.dispose();
    exceptionsController.dispose();
    suggestionDiffController.dispose();
    super.dispose();
  }
}

sealed class PrincipleDetailStoreState {
  const PrincipleDetailStoreState();

  factory PrincipleDetailStoreState.initial() =
      PrincipleDetailStoreInitialState;

  factory PrincipleDetailStoreState.loading() =
      PrincipleDetailStoreLoadingState;

  factory PrincipleDetailStoreState.failure(Failure failure) =
      PrincipleDetailStoreFailureState;

  factory PrincipleDetailStoreState.success(PrincipleDetailEntity detail) =
      PrincipleDetailStoreSuccessState;

  factory PrincipleDetailStoreState.deleted() =
      PrincipleDetailStoreDeletedState;
}

class PrincipleDetailStoreInitialState extends PrincipleDetailStoreState {
  const PrincipleDetailStoreInitialState();
}

class PrincipleDetailStoreLoadingState extends PrincipleDetailStoreState {
  const PrincipleDetailStoreLoadingState();
}

class PrincipleDetailStoreFailureState extends PrincipleDetailStoreState {
  const PrincipleDetailStoreFailureState(this.failure);

  final Failure failure;
}

class PrincipleDetailStoreSuccessState extends PrincipleDetailStoreState {
  const PrincipleDetailStoreSuccessState(this.detail);

  final PrincipleDetailEntity detail;
}

class PrincipleDetailStoreDeletedState extends PrincipleDetailStoreState {
  const PrincipleDetailStoreDeletedState();
}
