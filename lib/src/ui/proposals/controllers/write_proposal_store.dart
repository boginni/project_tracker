import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class WriteProposalStore extends ChangeNotifier {
  final titleController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  Failure? _failure;
  String? _writtenProposalId;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  String? get writtenProposalId => _writtenProposalId;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set writtenProposalId(String? value) {
    _writtenProposalId = value;
    notifyListeners();
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }
}
