import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/alignment_plan_entity.dart';

class CheckAlignmentStore extends ChangeNotifier {
  AlignmentPlanEntity? _plan;
  bool _isLoading = false;
  bool _isStarting = false;
  Failure? _failure;
  bool _isProcedureExpanded = false;
  String? _startedId;

  AlignmentPlanEntity? get plan => _plan;

  bool get isLoading => _isLoading;

  bool get isStarting => _isStarting;

  Failure? get failure => _failure;

  bool get isProcedureExpanded => _isProcedureExpanded;

  String? get startedId => _startedId;

  set plan(AlignmentPlanEntity? value) {
    _plan = value;
    notifyListeners();
  }

  set isLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  set isStarting(bool value) {
    _isStarting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set isProcedureExpanded(bool value) {
    _isProcedureExpanded = value;
    notifyListeners();
  }

  set startedId(String? value) {
    _startedId = value;
    notifyListeners();
  }
}
