import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myalbum/authentication/services/auth_services.dart';

class AuthenticationProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  User? _user;

  AuthenticationProvider() {
    _authService.userChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  bool get isLoading => _isLoading;
  User? get currentUser => _user;
  bool get isLoggedIn => _user != null;

  Future<void> signUp(
      String email,
      String password,
      String firstName,
      String lastName,
      BuildContext context,
      ) async {
    try {
      _isLoading = true;
      notifyListeners();

      User? user = await _authService.signUp(email, password, firstName, lastName);

      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account created successfully!")),
        );
        Navigator.pushNamedAndRemoveUntil(context, '/root', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Sign-up failed: ${e.message}")),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(
      String email,
      String password,
      BuildContext context,
      ) async {
    try {
      _isLoading = true;
      notifyListeners();

      User? user = await _authService.login(email, password);

      if (user != null) {
        Navigator.pushNamedAndRemoveUntil(context, '/root', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed: ${e.message}")),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout(BuildContext context) async {
    await _authService.logout();
    Navigator.pushReplacementNamed(context, '/');
    notifyListeners();
  }

  Future<Map<String, dynamic>?> getUserFirestoreData() async {
    if (_user != null) {
      return await _authService.getUserData(_user!.uid);
    }
    return null;
  }
}