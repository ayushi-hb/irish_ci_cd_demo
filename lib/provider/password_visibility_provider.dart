import 'package:flutter/foundation.dart';

class PasswordVisibilityProvider extends ChangeNotifier {
  bool _obscured = true;

  bool get obscured => _obscured;

  void toggle() {
    _obscured = !_obscured;
    notifyListeners();
  }
}
