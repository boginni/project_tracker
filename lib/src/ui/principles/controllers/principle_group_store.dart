import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class PrincipleGroupStore extends ChangeNotifier {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? _editingGroupId;
  bool _isSubmitting = false;
  Failure? _failure;
  bool _isDone = false;

  String? get editingGroupId => _editingGroupId;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  bool get isDone => _isDone;

  set editingGroupId(String? value) {
    _editingGroupId = value;
    notifyListeners();
  }

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set isDone(bool value) {
    _isDone = value;
    notifyListeners();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
