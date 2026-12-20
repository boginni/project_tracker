import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../diff/diff_row_entity.dart';
import '../diff/text_diff_format.dart';

class MarkdownDiffStore extends ChangeNotifier {
  MarkdownDiffStore({bool isRendered = true, bool isChangesOnly = true})
    : _isRendered = isRendered,
      _isChangesOnly = isChangesOnly;

  bool _isRendered;
  bool _isChangesOnly;
  Set<int> _expandedFolds = {};
  String? _oldText;
  String? _newText;
  List<DiffRowEntity>? _rows;
  bool _isDisposed = false;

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

  List<DiffRowEntity>? rowsFor(
    String oldText,
    String newText,
    TextDiffFormat differ,
  ) {
    if (_isShowing(oldText, newText) == false) {
      _oldText = oldText;
      _newText = newText;
      _rows = null;
      unawaited(_diffTexts(oldText, newText, differ));
    }

    return _rows;
  }

  bool _isShowing(String oldText, String newText) =>
      _oldText == oldText && _newText == newText;

  Future<void> _diffTexts(
    String oldText,
    String newText,
    TextDiffFormat differ,
  ) async {
    final rows = await Isolate.run(() => differ.diff(oldText, newText));

    if (_isDisposed || _isShowing(oldText, newText) == false) {
      return;
    }

    _rows = rows;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
