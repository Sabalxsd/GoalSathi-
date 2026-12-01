import 'package:flutter/foundation.dart';
import '../model/user_model.dart';
import '../repository/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository() {
    _init();
  }

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  UserModel? _currentUser;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _authRepository.currentFirebaseUser != null;

  // Listen to Firebase auth state on initialization
  void _init() {
    _authRepository.authStateChanges.listen((user) async {
      if (user != null) {
        _currentUser = await _authRepository.getUserProfile(user.uid);
      } else {
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  /// Sign Up Action
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _clearMessages();

    try {
      final user = await _authRepository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
      );
      _currentUser = user;
      _successMessage = 'Account created successfully!';
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  /// Sign In Action
  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    _setLoading(true);
    _clearMessages();

    try {
      final user = await _authRepository.signIn(
        identifier: identifier,
        password: password,
      );
      _currentUser = user;
      _successMessage = 'Signed in successfully!';
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  /// Reset Password Action
  Future<bool> resetPassword(String identifier) async {
    _setLoading(true);
    _clearMessages();

    try {
      await _authRepository.sendPasswordResetEmail(identifier);
      _successMessage = 'If an account exists, password reset instructions have been sent to the email.';
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  /// Sign Out Action
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authRepository.signOut();
      _currentUser = null;
      _clearMessages();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  /// Clear messages
  void clearMessages() {
    _clearMessages();
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
