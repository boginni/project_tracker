import 'package:flutter/foundation.dart';

class MarkdownDiffController extends ChangeNotifier {
  MarkdownDiffController({bool isRendered = true, bool isChangesOnly = true})
    : _isRendered = isRendered,
      _isChangesOnly = isChangesOnly;

  bool _isRendered;
  bool _isChangesOnly;
  Set<int> _expandedFolds = {};

  bool get isRendered => _isRendered;

  bool get isChangesOnly => _isChangesOnly;

  Set<int> get expandedFolds => _expandedFolds;

  set isRendered(bool value) {
    _isRendered = value;
    notifyListeners();
  }

  set isChangesOnly(bool value) {
    _isChangesOnly = value;
    notifyListeners();
  }

  void expandFold(int id) {
    _expandedFolds = {..._expandedFolds, id};
    notifyListeners();
  }

  void collapseAll() {
    _expandedFolds = {};
    notifyListeners();
  }
}
