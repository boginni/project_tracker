import 'package:flutter/foundation.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore();

  String? _selectedSection;

  String? get selectedSection => _selectedSection;

  set selectedSection(String? value) {
    _selectedSection = value;
    notifyListeners();
  }
}
