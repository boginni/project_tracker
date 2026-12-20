import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class AddStoryStore extends ChangeNotifier {
  final titleController = TextEditingController();
  final requestController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  Failure? _failure;
  String? _addedStoryId;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  String? get addedStoryId => _addedStoryId;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set addedStoryId(String? value) {
    _addedStoryId = value;
    notifyListeners();
  }

  @override
  void dispose() {
    titleController.dispose();
    requestController.dispose();
    super.dispose();
  }
}
