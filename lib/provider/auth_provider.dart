import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyAuthProvider with ChangeNotifier {
  // Firebase auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Current logged in user
  User? _currentUser;

  // Loading state
  bool _isLoading = false;

  // Error message to show user
  String _errorMessage = '';

  // Getters so other files can read these values
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  // Constructor - check if user is already logged in
  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  // Sign up with email and password
  Future<bool> signUp(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      _currentUser = result.user;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      // Show proper error messages
      if (e.code == 'weak-password') {
        _errorMessage = 'Password is too weak. Use at least 6 characters.';
      } else if (e.code == 'email-already-in-use') {
        _errorMessage = 'This email is already registered.';
      } else if (e.code == 'invalid-email') {
        _errorMessage = 'Please enter a valid email address.';
      } else {
        _errorMessage = 'Something went wrong. Please try again.';
      }

      notifyListeners();
      return false;
    }
  }

  // Login with email and password
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      _currentUser = result.user;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      if (e.code == 'user-not-found') {
        _errorMessage = 'No account found with this email.';
      } else if (e.code == 'wrong-password') {
        _errorMessage = 'Incorrect password. Please try again.';
      } else if (e.code == 'invalid-email') {
        _errorMessage = 'Please enter a valid email address.';
      } else {
        _errorMessage = 'Login failed. Please try again.';
      }

      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // Clear any old error messages
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
