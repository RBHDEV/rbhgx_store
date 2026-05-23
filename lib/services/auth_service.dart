import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<UserCredential> register(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(result.user!.uid).set({
        'email': email,
        'fullName': '',
        'phoneNumber': '',
        'locationState': '',
        'wishlist': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      return result;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String phoneNumber,
    required String locationState,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found.');
      }

      await user.updateDisplayName(fullName);
      await user.reload();

      await _firestore.collection('users').doc(user.uid).set({
        'email': user.email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'locationState': locationState,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No user found with this email.';
        case 'wrong-password':
          return 'Wrong password provided.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Password is too weak (min 6 characters).';
        case 'invalid-email':
          return 'Invalid email address.';
        case 'invalid-credential':
          return 'Invalid email or password.';
        default:
          return 'Authentication error: ${error.message}';
      }
    }
    return 'An unexpected error occurred.';
  }
}
