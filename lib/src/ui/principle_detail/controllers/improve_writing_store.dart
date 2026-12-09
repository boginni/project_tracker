import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/principle_writing_brief_entity.dart';

class ImproveWritingStore extends ChangeNotifier {
  PrincipleWritingBriefEntity? _brief;
  bool _isLoading = false;
  Failure? _failure;
  bool _isStarted = false;
  bool _isRulesExpanded = false;

  PrincipleWritingBriefEntity? get brief => _brief;

  bool get isLoading => _isLoading;

  Failure? get failure => _failure;

  bool get isStarted => _isStarted;

  bool get isRulesExpanded => _isRulesExpanded;

  set brief(PrincipleWritingBriefEntity? value) {
    _brief = value;
    notifyListeners();
  }

  set isLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set isStarted(bool value) {
    _isStarted = value;
    notifyListeners();
  }

  set isRulesExpanded(bool value) {
    _isRulesExpanded = value;
    notifyListeners();
  }
}
