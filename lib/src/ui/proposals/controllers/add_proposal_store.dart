import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

class AddProposalStore extends ChangeNotifier {
  final pathController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  Failure? _failure;
  String? _addedProposalId;

  bool get isSubmitting => _isSubmitting;

  Failure? get failure => _failure;

  String? get addedProposalId => _addedProposalId;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  set addedProposalId(String? value) {
    _addedProposalId = value;
    notifyListeners();
  }

  @override
  void dispose() {
    pathController.dispose();
    super.dispose();
  }
}
