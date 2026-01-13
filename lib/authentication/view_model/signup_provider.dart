import 'package:flutter/material.dart';

class SignUpProvider extends ChangeNotifier {
  bool _isVisible = false;
  bool get isVisible => _isVisible;

  void toggle() {
    _isVisible = !_isVisible;
    notifyListeners();
  }
}
