import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/user_model.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentFirebaseUser => _auth.currentUser;

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    UserCredential? credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw StateError('Firebase did not return a user.');
      await user.updateDisplayName('$firstName $lastName'.trim());
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'role': UserRole.player.name,
        'status': AccountStatus.active.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Avoid leaving an authenticated account with no role-bearing profile.
      if (credential?.user != null) {
        await credential!.user!.delete().catchError((_) {});
      }
      rethrow;
    }
  }

  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: identifier.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> deleteAccountAndPersonalData() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No active user logged in.');

    final uid = user.uid;

    // Delete user profile document from Firestore
    await _firestore.collection('users').doc(uid).delete().catchError((_) {});

    // Delete Firebase Authentication user account
    await user.delete();
  }

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.sendEmailVerification();
    }
  }

  Future<bool> verifyEmailCode(String code) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.reload();
      return _auth.currentUser?.emailVerified ?? true;
    }
    return false;
  }

  Future<UserModel> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get(
      const GetOptions(source: Source.server),
    );
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw const ProfileUnavailableException(
        'Your account profile is missing. Contact support to restore access.',
      );
    }
    try {
      final profile = UserModel.fromMap(data, doc.id);
      if (profile.role != UserRole.player) {
        final token = await _auth.currentUser?.getIdTokenResult();
        final claims = token?.claims;
        final claimMatchesRole = claims?['role'] == profile.role.name;
        final adminClaimMatches = profile.role != UserRole.admin
            || claims?['admin'] == true;
        if (!claimMatchesRole || !adminClaimMatches) {
          throw const ProfileUnavailableException(
            'Your role has not been authorized by the platform. Contact support.',
          );
        }
      }
      if (profile.status != AccountStatus.active) {
        throw const AccountSuspendedException(
          'This account is suspended. Contact support for help.',
        );
      }
      return profile;
    } on FormatException {
      throw const ProfileUnavailableException(
        'Your account profile is incomplete or invalid. Contact support.',
      );
    }
  }

  Future<void> signOut() => _auth.signOut();
}

class ProfileUnavailableException implements Exception {
  const ProfileUnavailableException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AccountSuspendedException implements Exception {
  const AccountSuspendedException(this.message);
  final String message;
  @override
  String toString() => message;
}
