import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class CommitStore extends ChangeNotifier {
  final messageController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isCommitting = false;
  Failure? _failure;

  bool get isCommitting => _isCommitting;

  Failure? get failure => _failure;

  set isCommitting(bool value) {
    _isCommitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
