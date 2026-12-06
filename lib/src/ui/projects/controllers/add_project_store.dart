import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class AddProjectStore extends ChangeNotifier {
  final pathController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  Failure? _failure;
  bool _isAdded = false;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  bool get isAdded => _isAdded;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set isAdded(bool value) {
    _isAdded = value;
    notifyListeners();
  }

  @override
  void dispose() {
    pathController.dispose();
    super.dispose();
  }
}
