import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/signup_service.dart';

class SignupViewModel extends ChangeNotifier {
  final SignupService _service = SignupService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<User?> signup({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final user = await _service.register(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );

    if (user == null) {
      _errorMessage = "Failed to signup";
    }

    _isLoading = false;
    notifyListeners();
    return user;
  }
}
