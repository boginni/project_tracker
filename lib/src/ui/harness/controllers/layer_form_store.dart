import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class LayerFormStore extends ChangeNotifier {
  final pathController = TextEditingController();
  final nameController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? _setupId;

  String? get setupId => _setupId;

  set setupId(String? value) {
    _setupId = value;
    notifyListeners();
  }

  bool _isSubmitting = false;
  Failure? _failure;
  bool _isCreated = false;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  bool get isCreated => _isCreated;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set isCreated(bool value) {
    _isCreated = value;
    notifyListeners();
  }

  @override
  void dispose() {
    pathController.dispose();
    nameController.dispose();
    super.dispose();
  }
}
