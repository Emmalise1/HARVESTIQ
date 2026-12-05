import 'package:firebase_auth/firebase_auth.dart';

import 'cloud_auth.dart';

class FirebaseCloudAuth implements CloudAuth {
  FirebaseCloudAuth({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  bool get isAvailable => true;

  @override
  CloudSession? get currentSession => _session(_auth.currentUser);

  CloudSession? _session(User? user) {
    if (user == null) return null;
    return CloudSession(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  @override
  Future<CloudSession> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const CloudAuthFailure('unknown', 'The account could not be created.');
      }
      await user.updateDisplayName(name.trim());
      await user.reload();
      return _session(_auth.currentUser) ?? _session(user)!;
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  @override
  Future<CloudSession> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const CloudAuthFailure('unknown', 'Sign in did not complete. Please try again.');
      }
      return _session(user)!;
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const CloudAuthFailure('unauthenticated', 'Sign in again to update your profile.');
    }
    try {
      await user.updateDisplayName(name.trim());
      await user.reload();
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  @override
  Future<void> updateEmail(String email) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const CloudAuthFailure('unauthenticated', 'Sign in again to update your profile.');
    }
    try {
      await user.verifyBeforeUpdateEmail(email.trim().toLowerCase());
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const CloudAuthFailure('unauthenticated', 'Sign in again to delete your account.');
    }
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw CloudAuthFailure(error.code, _message(error));
    }
  }

  String _message(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact your administrator.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'That email and password combination is not correct.';
      case 'email-already-in-use':
        return 'An account already exists for this email address. Sign in instead.';
      case 'weak-password':
        return 'Please choose a password with at least eight characters.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'operation-not-allowed':
        return 'Email and password sign in is not enabled for this Firebase project.';
      case 'requires-recent-login':
        return 'Please sign in again before making this change.';
      case 'missing-email':
        return 'This account has no email address to confirm.';
      default:
        return error.message ?? 'Something went wrong. Please try again.';
    }
  }
}
