import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class NewPrincipleStore extends ChangeNotifier {
  final titleController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  Failure? _failure;
  String? _createdPrincipleId;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  String? get createdPrincipleId => _createdPrincipleId;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set createdPrincipleId(String? value) {
    _createdPrincipleId = value;
    notifyListeners();
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }
}
