import 'package:flutter/material.dart';

import '../../../domain/dto/entities/git_action_result_entity.dart';

class QuickCommitStore extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final messageController = TextEditingController();

  List<String> _projectNames = [];
  bool _isSubmitting = false;
  List<GitActionResultEntity>? _results;

  List<String> get projectNames => _projectNames;

  set projectNames(List<String> value) {
    _projectNames = value;
    notifyListeners();
  }

  bool get isSubmitting => _isSubmitting;

  set isSubmitting(bool value) {
    _isSubmitting = value;
    notifyListeners();
  }

  List<GitActionResultEntity>? get results => _results;

  set results(List<GitActionResultEntity>? value) {
    _results = value;
    notifyListeners();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
