import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../model/user_model.dart';
import '../repository/auth_repository.dart';

enum AuthPhase {
  checking,
  signedOut,
  loadingProfile,
  authorized,
  profileUnavailable,
  accountSuspended,
  error,
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository() {
    _subscription = _authRepository.authStateChanges.listen(
      _onAuthChanged,
      onError: (Object error) => _setFailure(error),
    );
  }

  final AuthRepository _authRepository;
  late final StreamSubscription<User?> _subscription;

  AuthPhase _phase = AuthPhase.checking;
  AuthPhase get phase => _phase;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  String? _successMessage;
  String? get successMessage => _successMessage;
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _phase == AuthPhase.authorized;

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      _currentUser = null;
      _errorMessage = null;
      _phase = AuthPhase.signedOut;
      notifyListeners();
      return;
    }

    _phase = AuthPhase.loadingProfile;
    _currentUser = null;
    notifyListeners();
    try {
      final profile = await _authRepository.getUserProfile(user.uid);
      if (user.uid != _authRepository.currentFirebaseUser?.uid) return;
      _currentUser = profile;
      _errorMessage = null;
      _phase = AuthPhase.authorized;
    } on AccountSuspendedException catch (error) {
      _currentUser = null;
      _errorMessage = error.message;
      _phase = AuthPhase.accountSuspended;
    } on ProfileUnavailableException catch (error) {
      _currentUser = null;
      _errorMessage = error.message;
      _phase = AuthPhase.profileUnavailable;
    } catch (error) {
      _currentUser = null;
      _errorMessage = _messageFor(error);
      _phase = AuthPhase.error;
    }
    notifyListeners();
  }

  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _beginAction();
    try {
      await _authRepository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
      );
      // Firebase emits authStateChanges as soon as Auth creates the account,
      // potentially before its Firestore profile write finishes.
      await retryProfileLoad();
      _successMessage = 'Account created. Your player profile is ready.';
      _finishAction();
      return true;
    } catch (error) {
      _errorMessage = _messageFor(error);
      _finishAction();
      return false;
    }
  }

  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    _beginAction();
    try {
      await _authRepository.signIn(identifier: identifier, password: password);
      _successMessage = 'Signed in successfully.';
      _finishAction();
      return true;
    } catch (error) {
      _errorMessage = _messageFor(error);
      _finishAction();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _beginAction();
    try {
      await _authRepository.sendPasswordResetEmail(email);
      _successMessage = 'If the account exists, reset instructions have been sent.';
      _finishAction();
      return true;
    } catch (error) {
      _errorMessage = _messageFor(error);
      _finishAction();
      return false;
    }
  }

  Future<bool> sendEmailVerification() async {
    _beginAction();
    try {
      await _authRepository.sendEmailVerification();
      _successMessage = 'Verification code has been sent to your email.';
      _finishAction();
      return true;
    } catch (error) {
      _errorMessage = _messageFor(error);
      _finishAction();
      return false;
    }
  }

  Future<bool> verifyEmailCode(String code) async {
    _beginAction();
    try {
      final verified = await _authRepository.verifyEmailCode(code);
      if (verified) {
        _successMessage = 'Email verified successfully!';
      } else {
        _errorMessage = 'Invalid or expired verification code. Try again.';
      }
      _finishAction();
      return verified;
    } catch (error) {
      _errorMessage = _messageFor(error);
      _finishAction();
      return false;
    }
  }

  Future<bool> deleteAccountAndPersonalData() async {
    _beginAction();
    try {
      await _authRepository.deleteAccountAndPersonalData();
      _currentUser = null;
      _phase = AuthPhase.signedOut;
      _successMessage = 'Your account and personal data have been permanently deleted.';
      _finishAction();
      return true;
    } catch (error) {
      _errorMessage = _messageFor(error);
      _finishAction();
      return false;
    }
  }

  Future<void> retryProfileLoad() async {
    final user = _authRepository.currentFirebaseUser;
    if (user != null) await _onAuthChanged(user);
  }

  Future<void> signOut() async {
    _beginAction();
    try {
      await _authRepository.signOut();
      _currentUser = null;
      _phase = AuthPhase.signedOut;
      _errorMessage = null;
    } catch (error) {
      _errorMessage = _messageFor(error);
    } finally {
      _finishAction();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _beginAction() {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _finishAction() {
    _isLoading = false;
    notifyListeners();
  }

  void _setFailure(Object error) {
    _phase = AuthPhase.error;
    _errorMessage = _messageFor(error);
    notifyListeners();
  }

  String _messageFor(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
        case 'invalid-credential':
          return 'The email or password is incorrect.';
        case 'wrong-password':
          return 'The email or password is incorrect.';
        case 'email-already-in-use':
          return 'An account already exists for this email address.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'weak-password':
          return 'Choose a stronger password.';
        case 'user-disabled':
          return 'This account is disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Try again later.';
        case 'network-request-failed':
          return 'Network connection failed. Check your internet connection.';
      }
      return error.message ?? 'Authentication failed. Please try again.';
    }
    return 'Could not verify your account profile. Check your connection and retry.';
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
