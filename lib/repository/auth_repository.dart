import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // Stream of authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current logged-in Firebase user
  User? get currentFirebaseUser => _auth.currentUser;

  /// Sign up user with Email & Password, and store user metadata in Firestore
  Future<UserModel> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      // 1. Create Firebase Auth User
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('User creation failed. Please try again.');
      }

      // Update Firebase Auth Display Name
      await firebaseUser.updateDisplayName('$firstName $lastName'.trim());

      // 2. Create User Model
      final userModel = UserModel(
        uid: firebaseUser.uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        createdAt: DateTime.now(),
      );

      // 3. Save User metadata to Cloud Firestore under 'users' collection
      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(userModel.toMap());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Sign in user with Email or Phone Number & Password
  Future<UserModel> signIn({
    required String identifier,
    required String password,
  }) async {
    try {
      String emailToUse = identifier.trim();

      // If user provided a phone number instead of an email address
      if (!emailToUse.contains('@')) {
        emailToUse = await _findEmailByPhone(emailToUse);
      }

      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: emailToUse,
        password: password,
      );

      final User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('Sign in failed. User not found.');
      }

      // Fetch user profile from Firestore
      final userModel = await getUserProfile(firebaseUser.uid);
      return userModel ??
          UserModel(
            uid: firebaseUser.uid,
            firstName: firebaseUser.displayName ?? 'User',
            lastName: '',
            email: firebaseUser.email ?? '',
            phone: '',
          );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Send Password Reset Email
  Future<void> sendPasswordResetEmail(String identifier) async {
    try {
      String emailToUse = identifier.trim();

      if (!emailToUse.contains('@')) {
        emailToUse = await _findEmailByPhone(emailToUse);
      }

      await _auth.sendPasswordResetEmail(email: emailToUse);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Fetch user profile from Cloud Firestore by UID
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Helper to lookup account email by phone number from Firestore
  Future<String> _findEmailByPhone(String phone) async {
    final querySnapshot = await _firestore
        .collection('users')
        .where('phone', isEqualTo: phone.trim())
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw Exception('No account found matching phone number "$phone".');
    }

    final data = querySnapshot.docs.first.data();
    final email = data['email'] as String?;
    if (email == null || email.isEmpty) {
      throw Exception('No email associated with this account.');
    }
    return email;
  }

  /// Map Firebase Auth exceptions to user-friendly messages
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email or phone number.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists for this email address.';
      case 'invalid-email':
        return 'The email address provided is invalid.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed login attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network connection failed. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication error occurred. Please try again.';
    }
  }
}
