import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:flutter/foundation.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore();

  final account = AccountSettingsStore();

  String? _selectedSection;

  String? get selectedSection => _selectedSection;

  set selectedSection(String? value) {
    _selectedSection = value;
    notifyListeners();
  }

  @override
  void dispose() {
    account.dispose();
    super.dispose();
  }
}
